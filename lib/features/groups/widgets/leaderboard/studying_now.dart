import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../models/group_statistics.dart';

// rebuilds when the session of a member runs out, no update comes for that
class StudyingNow extends StatefulWidget {
  const StudyingNow({super.key, required this.member, required this.builder});

  final MemberStudyData member;
  final Widget Function(BuildContext context, bool isStudying) builder;

  @override
  State<StudyingNow> createState() => _StudyingNowState();
}

class _StudyingNowState extends State<StudyingNow> {
  late final AppLifecycleListener _lifecycle;
  Timer? _end;

  bool get _isStudying {
    if (!widget.member.isStudying) return false;
    final until = widget.member.sessionRunUntil;
    return until == null || DateTime.now().isBefore(until);
  }

  @override
  void initState() {
    super.initState();
    // timers stand still while the device sleeps
    _lifecycle = AppLifecycleListener(onResume: _check);
    _waitForEnd();
  }

  @override
  void didUpdateWidget(StudyingNow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _waitForEnd();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _end?.cancel();
    super.dispose();
  }

  void _waitForEnd() {
    _end?.cancel();
    final until = widget.member.sessionRunUntil;
    if (until == null || !_isStudying) return;
    _end = Timer(until.difference(DateTime.now()), _check);
  }

  // waits again when the timer was ahead of the clock
  void _check() {
    _waitForEnd();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isStudying);
}
