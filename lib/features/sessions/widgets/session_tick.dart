import 'dart:async';

import 'package:flutter/material.dart';

// redraws only itself, each time the elapsed time reaches the next full second
class SessionTick extends StatefulWidget {
  const SessionTick({
    super.key,
    required this.elapsed,
    this.runs = true,
    required this.builder,
  });

  // without it the last time stays, for a session that is leaving the screen
  final Duration Function()? elapsed;
  final bool runs;
  final Widget Function(BuildContext context, int seconds) builder;

  @override
  State<SessionTick> createState() => _SessionTickState();
}

class _SessionTickState extends State<SessionTick> {
  Timer? _timer;
  bool _isVisible = true;
  Duration _elapsed = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // a page pushed above this one covers it
    _isVisible = TickerMode.of(context);
    _read();
  }

  @override
  void didUpdateWidget(SessionTick oldWidget) {
    super.didUpdateWidget(oldWidget);
    _read();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _read() {
    _timer?.cancel();
    final elapsed = widget.elapsed;
    if (elapsed == null) return;
    _elapsed = elapsed();
    if (!widget.runs || !_isVisible) return;
    const second = Duration.microsecondsPerSecond;
    _timer = Timer(
      Duration(microseconds: second - _elapsed.inMicroseconds % second),
      () => setState(_read),
    );
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _elapsed.inSeconds);
}
