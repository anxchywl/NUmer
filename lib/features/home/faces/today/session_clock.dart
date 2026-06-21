import 'dart:async';

import 'package:flutter/material.dart';

import 'today_face_data.dart';

// the only part of the tile that rebuilds every second
class SessionClock extends StatefulWidget {
  const SessionClock({super.key, required this.session, required this.style});

  final TodaySession session;
  final TextStyle style;

  @override
  State<SessionClock> createState() => _SessionClockState();
}

class _SessionClockState extends State<SessionClock> {
  late final Timer _tick = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _tick;
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Text(formatClock(widget.session.shown()), style: widget.style);
}

String formatClock(Duration time) {
  final seconds = time.isNegative ? 0 : time.inSeconds;
  String two(int value) => value.toString().padLeft(2, '0');
  final rest = '${two(seconds ~/ 60 % 60)}:${two(seconds % 60)}';
  return seconds < 3600 ? rest : '${seconds ~/ 3600}:$rest';
}
