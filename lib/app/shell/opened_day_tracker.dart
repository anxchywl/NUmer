import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:numer_app/core/data/calendar_days.dart';

class OpenedDayTracker extends StatefulWidget {
  const OpenedDayTracker({
    super.key,
    required this.isReady,
    required this.record,
    required this.onOpened,
    required this.builder,
    this.clock = DateTime.now,
  });

  final bool Function() isReady;
  final Future<bool> Function(DateTime day) record;
  final void Function(bool added) onOpened;
  final Widget Function(BuildContext context, DateTime? day) builder;
  final DateTime Function() clock;

  @override
  State<OpenedDayTracker> createState() => _OpenedDayTrackerState();
}

class _OpenedDayTrackerState extends State<OpenedDayTracker> {
  late final AppLifecycleListener _lifecycle;
  DateTime? _day;
  Timer? _timer;
  bool _recording = false;

  bool get _isForeground =>
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state == AppLifecycleState.resumed) {
          _check();
        } else {
          _timer?.cancel();
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
  }

  void _check() {
    _timer?.cancel();
    if (!_isForeground) return;
    final now = widget.clock();
    final untilMidnight = now.addDays(1).difference(now);
    // the clock or time zone can change while the app stays open
    const interval = Duration(minutes: 1);
    _timer = Timer(untilMidnight < interval ? untilMidnight : interval, _check);
    final day = DateTime.utc(now.year, now.month, now.day);
    if (_day == day || _recording || !widget.isReady()) return;
    if (!isDayNumber(day.dayNumber)) return;
    unawaited(_record(day));
  }

  Future<void> _record(DateTime day) async {
    _recording = true;
    try {
      final added = await widget.record(day);
      if (!mounted || !widget.isReady()) return;
      widget.onOpened(added);
      if (_isForeground && widget.clock().dayNumber == day.dayNumber) {
        setState(() => _day = day);
      }
    } finally {
      _recording = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _day);
}
