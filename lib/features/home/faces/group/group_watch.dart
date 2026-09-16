import 'dart:async';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import 'package:numer_app/features/groups/groups.dart';

import 'group_face_data.dart';

const _nudgeCooldown = Duration(hours: 1);

const _firstRetry = Duration(seconds: 2);
const _maximumRetries = 5;

// firestore answers an unknown query offline before the server could
const _serverPatience = Duration(seconds: 5);

const _period = StatisticsPeriod.last7Days;

// the first group of an account, live between start and stop
class GroupWatch extends ChangeNotifier {
  GroupWatch(
    this._groups,
    this.uid, {
    required Listenable study,
    DateTime Function() now = DateTime.now,
    int Function(String uid, StatisticsPeriod period, DateTime now) ownSeconds =
        ownStudySeconds,
  }) : _study = study,
       _now = now,
       _readOwnSeconds = ownSeconds;

  final GroupService _groups;
  final String uid;
  final DateTime Function() _now;

  // tells when something was studied or hidden here
  final Listenable _study;
  final int Function(String, StatisticsPeriod, DateTime) _readOwnSeconds;

  StreamSubscription<Object?>? _memberships;
  StreamSubscription<Object?>? _group;
  StreamSubscription<Object?>? _statistics;
  StreamSubscription<Object?>? _cooldown;
  Timer? _cooldownEnd;

  Timer? _retry;
  Timer? _silence;
  int _retries = 0;

  bool _started = false;
  bool _disposed = false;
  bool _watchesNudges = false;
  bool _hasNoGroup = false;
  bool _failed = false;
  String? _groupId;
  String _name = '';
  bool _hasNudges = true;
  GroupStatistics? _stats;

  // your time as stored here, only while the server does not list you
  int _ownSeconds = 0;
  bool _followsStudy = false;

  String? _nudgeTarget;
  DateTime? _confirmedAt;

  // our own nudge until the server confirms or refuses it
  DateTime? _sentAt;

  GroupFaceData get data {
    if (_hasNoGroup) return const GroupFaceData(status: GroupFaceStatus.none);
    final stats = _stats;
    if (stats != null) {
      return GroupFaceData.of(
        name: _name,
        stats: stats,
        uid: uid,
        now: _now(),
        ownSeconds: _ownSeconds,
        hasNudges: _hasNudges,
      );
    }
    return _failed
        ? GroupFaceData(status: GroupFaceStatus.unavailable, name: _name)
        : GroupFaceData.loading(name: _name);
  }

  // null when the member can be nudged now
  Duration? get nudgeWait {
    final waits = [
      for (final at in [_confirmedAt, _sentAt])
        if (at != null) at.add(_nudgeCooldown).difference(_now()),
    ].where((wait) => wait > Duration.zero);
    return waits.isEmpty ? null : waits.reduce((a, b) => a > b ? a : b);
  }

  // only the large tile has a finger, the others skip the extra read
  set watchesNudges(bool value) {
    if (_watchesNudges == value) return;
    _watchesNudges = value;
    if (_started) _followNudgeTarget();
  }

  void start() {
    if (_started || uid.isEmpty) return;
    _started = true;
    _retries = 0;
    _followStudy();
    _listen();
  }

  void _listen() {
    _memberships = _groups
        .watchKnownMemberships(uid)
        .listen(_onMemberships, onError: (Object _) => _onError(leave: _stop));
  }

  // what was shown last stays on the tile
  void stop() {
    _started = false;
    _retry?.cancel();
    _stop();
  }

  // the statistics of a new day are another query
  void onNewDay() {
    if (_started) {
      stop();
      start();
    }
    notifyListeners();
  }

  void _stop() {
    _leaveStudy();
    _silence?.cancel();
    _memberships?.cancel();
    _memberships = null;
    _leaveGroup();
  }

  void _leaveGroup() {
    _group?.cancel();
    _statistics?.cancel();
    _group = null;
    _statistics = null;
    _leaveNudgeTarget();
  }

  // the groups tab lists the same query, its first group is on top there too
  void _onMemberships(List<GroupMembership>? memberships) {
    _silence?.cancel();
    if (memberships == null) return _waitForServer();
    final groupId = memberships.firstOrNull?.groupId;
    _hasNoGroup = groupId == null;
    if (groupId != _groupId) {
      _leaveGroup();
      _groupId = groupId;
      _name = '';
      _hasNudges = true;
      _stats = null;
      _failed = false;
      _retries = 0;
    }
    if (groupId != null && _statistics == null) _enterGroup(groupId);
    notifyListeners();
  }

  void _waitForServer() => _silence = Timer(_serverPatience, () {
    _failed = true;
    notifyListeners();
  });

  void _enterGroup(String groupId) {
    _retry?.cancel();
    void onError(Object _) => _onError(leave: _leaveGroup);
    _group = _groups.watchGroup(groupId).listen((group) {
      _name = group?.name ?? _name;
      _hasNudges = group?.rules.nudges ?? _hasNudges;
      _followNudgeTarget();
      notifyListeners();
    }, onError: onError);
    _statistics = _groups.watchGroupStatistics(groupId, _period).listen((
      stats,
    ) {
      _stats = stats;
      _followStudy();
      _failed = false;
      _followNudgeTarget();
      notifyListeners();
    }, onError: onError);
  }

  // an error ends its stream, the next memberships or the timer open it again
  void _onError({required void Function() leave}) {
    leave();
    _failed = true;
    _retry?.cancel();
    if (_retries < _maximumRetries) {
      _retry = Timer(_firstRetry * (1 << _retries++), _tryAgain);
    }
    notifyListeners();
  }

  void _tryAgain() {
    final groupId = _groupId;
    if (_memberships == null) {
      _listen();
    } else if (groupId != null && _statistics == null) {
      _enterGroup(groupId);
    }
  }

  void _followStudy() {
    final stats = _stats;
    if (stats == null || isListed(stats.members, uid)) return _leaveStudy();
    _ownSeconds = _readOwnSeconds(uid, _period, _now());
    if (_followsStudy) return;
    _followsStudy = true;
    _study.addListener(_onStudied);
  }

  void _leaveStudy() {
    if (_followsStudy) _study.removeListener(_onStudied);
    _followsStudy = false;
  }

  void _onStudied() {
    final before = _ownSeconds;
    _followStudy();
    if (before == _ownSeconds) return;
    _followNudgeTarget();
    notifyListeners();
  }

  void _followNudgeTarget() {
    final target = _watchesNudges && _stats != null ? data.nudgeable?.id : null;
    if (target == _nudgeTarget && (target == null || _cooldown != null)) return;
    if (target != _nudgeTarget) _confirmedAt = _sentAt = null;
    _leaveNudgeTarget();
    _nudgeTarget = target;
    if (target == null) return;
    _cooldown = _groups
        .watchNudgeCooldown(groupId: _groupId!, targetUserId: target)
        .listen(
          (at) {
            // a write of our own arrives without its server time first
            if (at == null) return;
            _confirmedAt = at;
            _onCooldownChanged();
          },
          // without it the server still refuses a nudge that is too early
          onError: (Object _) {},
        );
  }

  void _leaveNudgeTarget() {
    _cooldown?.cancel();
    _cooldown = null;
    _cooldownEnd?.cancel();
    _cooldownEnd = null;
  }

  void _onCooldownChanged() {
    _cooldownEnd?.cancel();
    final wait = nudgeWait;
    _cooldownEnd = wait == null ? null : Timer(wait, notifyListeners);
    notifyListeners();
  }

  // the finger is used up at once and comes back when the call fails
  Future<NudgeResult> nudge() async {
    final (groupId, target) = (_groupId, _nudgeTarget);
    if (groupId == null || target == null || nudgeWait != null) {
      return NudgeResult.sent;
    }
    _sentAt = _now();
    _onCooldownChanged();
    try {
      await _groups.sendNudge(groupId: groupId, targetUserId: target);
      return NudgeResult.sent;
    } on StateError catch (error) {
      _onNudgeFailed(target);
      return NudgeResult.refused(error.message);
    } on FirebaseException {
      // the service reads the cooldown first, which can fail offline
      _onNudgeFailed(target);
      return NudgeResult.failed;
    }
  }

  void _onNudgeFailed(String target) {
    if (_disposed || _nudgeTarget != target) return;
    _sentAt = null;
    _onCooldownChanged();
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    super.dispose();
  }
}
