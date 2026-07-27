import 'dart:async';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../data/group_service.dart';
import '../models/group_statistics.dart';
import 'nudge_button.dart';
import 'nudge_result.dart';

const _cooldown = Duration(hours: 1);

// the finger of one member, used up for an hour after a nudge
class MemberNudge extends StatefulWidget {
  const MemberNudge({
    super.key,
    required this.groupId,
    required this.member,
    required this.name,
    required this.isStudying,
    required this.drawn,
  });

  final String groupId;
  final MemberStudyData member;
  final String name;
  final bool isStudying;
  final double drawn;

  @override
  State<MemberNudge> createState() => _MemberNudgeState();
}

class _MemberNudgeState extends State<MemberNudge> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<DateTime?>? _cooldowns;
  Timer? _end;
  DateTime? _confirmedAt;

  // our own nudge until the server confirms or refuses it
  DateTime? _sentAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onChanged);
    _cooldowns = context
        .read<GroupService>()
        .watchNudgeCooldown(
          groupId: widget.groupId,
          targetUserId: widget.member.userId,
        )
        .listen(
          (at) {
            // a write of our own arrives without its server time first
            if (at == null) return;
            _confirmedAt = at;
            _onChanged();
          },
          // without it the server still refuses a nudge that is too early
          onError: (Object _) {},
        );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _cooldowns?.cancel();
    _end?.cancel();
    super.dispose();
  }

  Duration? get _wait {
    final now = DateTime.now();
    Duration? longest;
    for (final at in [_confirmedAt, _sentAt]) {
      final wait = at?.add(_cooldown).difference(now);
      if (wait == null || wait <= Duration.zero) continue;
      if (longest == null || wait > longest) longest = wait;
    }
    return longest;
  }

  void _onChanged() {
    _end?.cancel();
    final wait = _wait;
    if (wait != null) _end = Timer(wait, () => setState(() {}));
    setState(() {});
  }

  bool get _isRefused =>
      !widget.member.allowsNudges || !widget.member.canReceiveNudges;

  Future<void> _tap() async {
    final l10n = AppLocalizations.of(context)!;
    final wait = _wait;
    if (wait != null) {
      final minutes = wait.inMinutes;
      return _say(
        minutes > 0
            ? l10n.nudgeWaitMinutes(minutes)
            : l10n.nudgeWaitSeconds(wait.inSeconds),
      );
    }
    if (!widget.member.allowsNudges) return _say(l10n.userProhibitedNudge);
    if (!widget.member.canReceiveNudges) {
      return _say(l10n.memberCannotReceiveNudges);
    }
    _sentAt = DateTime.now();
    _onChanged();
    final result = await _send();
    if (!mounted || result == NudgeResult.sent) return;
    _sentAt = null;
    _onChanged();
    final message = result.message(l10n);
    if (message != null) _say(message);
  }

  Future<NudgeResult> _send() async {
    try {
      await context.read<GroupService>().sendNudge(
        groupId: widget.groupId,
        targetUserId: widget.member.userId,
      );
      return NudgeResult.sent;
    } on StateError catch (error) {
      return NudgeResult.refused(error.message);
    } on FirebaseException {
      // the service reads the cooldown first, which can fail offline
      return NudgeResult.failed;
    }
  }

  void _say(String message) => showAppMessage(context, message, isError: true);

  @override
  Widget build(BuildContext context) => NudgeButton(
    name: widget.name,
    nudged: _wait != null,
    onTap: _tap,
    drawn: widget.drawn,
    isRefused: _isRefused,
    isStill: widget.isStudying || widget.member.studyTimeSeconds >= 60,
  );
}
