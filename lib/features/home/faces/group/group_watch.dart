import 'dart:async';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import 'package:numer_app/features/groups/groups.dart';

import 'group_face_data.dart';

const _nudgeCooldown = Duration(hours: 1);

// the first group of an account, live between start and stop
class GroupWatch extends ChangeNotifier {
  GroupWatch(this._groups, this.uid, {DateTime Function() now = DateTime.now})
    : _now = now;

  final GroupService _groups;
  final String uid;
  final DateTime Function() _now;

  StreamSubscription<Object?>? _memberships;
  StreamSubscription<Object?>? _group;
  StreamSubscription<Object?>? _statistics;
  StreamSubscription<Object?>? _cooldown;
  Timer? _cooldownEnd;

  bool _started = false;
  bool _disposed = false;
  bool _watchesNudges = false;
  bool _hasNoGroup = false;
  bool _failed = false;
  String? _groupId;
  String _name = '';
  GroupStatistics? _stats;

  String? _nudgeTarget;
  DateTime? _nudgedAt;

  GroupFaceData get data {
    if (_hasNoGroup) return const GroupFaceData(status: GroupFaceStatus.none);
    final stats = _stats;
    if (stats != null) {
      return GroupFaceData.of(name: _name, stats: stats, uid: uid, now: _now());
    }
    return _failed
        ? GroupFaceData(status: GroupFaceStatus.unavailable, name: _name)
        : GroupFaceData.loading(name: _name);
  }

  // null when the member can be nudged now
  Duration? get nudgeWait {
    final nudgedAt = _nudgedAt;
    if (nudgedAt == null) return null;
    final left = nudgedAt.add(_nudgeCooldown).difference(_now());
    return left > Duration.zero ? left : null;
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
    _memberships = _groups
        .watchUserMemberships(uid)
        .listen(_onMemberships, onError: _onError);
  }

  // what was shown last stays on the tile
  void stop() {
    _started = false;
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
  void _onMemberships(List<GroupMembership> memberships) {
    _failed = false;
    final groupId = memberships.firstOrNull?.groupId;
    _hasNoGroup = groupId == null;
    if (groupId != _groupId) {
      _leaveGroup();
      _groupId = groupId;
      _name = '';
      _stats = null;
    }
    if (groupId != null && _statistics == null) _enterGroup(groupId);
    notifyListeners();
  }

  void _enterGroup(String groupId) {
    _group = _groups.watchGroup(groupId).listen((group) {
      _name = group?.name ?? _name;
      notifyListeners();
    }, onError: _onError);
    _statistics = _groups
        .watchGroupStatistics(groupId, StatisticsPeriod.last7Days)
        .listen((stats) {
          _stats = stats;
          _failed = false;
          _followNudgeTarget();
          notifyListeners();
        }, onError: _onError);
  }

  void _onError(Object _) {
    _failed = true;
    notifyListeners();
  }

  void _followNudgeTarget() {
    final target = _watchesNudges && _stats != null ? data.nudgeable?.id : null;
    if (target == _nudgeTarget && (target == null || _cooldown != null)) return;
    if (target != _nudgeTarget) _nudgedAt = null;
    _leaveNudgeTarget();
    _nudgeTarget = target;
    if (target == null) return;
    _cooldown = _groups
        .watchNudgeCooldown(groupId: _groupId!, targetUserId: target)
        .listen((at) {
          // a write of our own arrives without its server time first
          if (at != null) _setNudgedAt(at);
        }, onError: _onError);
  }

  void _leaveNudgeTarget() {
    _cooldown?.cancel();
    _cooldown = null;
    _cooldownEnd?.cancel();
    _cooldownEnd = null;
  }

  void _setNudgedAt(DateTime? at) {
    _nudgedAt = at;
    _cooldownEnd?.cancel();
    final wait = nudgeWait;
    _cooldownEnd = wait == null ? null : Timer(wait, notifyListeners);
    notifyListeners();
  }

  // the finger is used up at once and comes back when the call fails
  Future<bool> nudge() async {
    final (groupId, target) = (_groupId, _nudgeTarget);
    if (groupId == null || target == null || nudgeWait != null) return true;
    _setNudgedAt(_now());
    try {
      await _groups.sendNudge(groupId: groupId, targetUserId: target);
      return true;
    } on StateError {
      return _nudgeFailed(target);
    } on FirebaseException {
      // the service reads the cooldown first, which can fail offline
      return _nudgeFailed(target);
    }
  }

  bool _nudgeFailed(String target) {
    if (!_disposed && _nudgeTarget == target) _setNudgedAt(null);
    return false;
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    super.dispose();
  }
}
