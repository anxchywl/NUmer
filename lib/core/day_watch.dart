import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:numer_app/core/data/calendar_days.dart';

// tells a screen about local midnight, also when it passed while the app slept
mixin DayWatch<T extends StatefulWidget> on State<T> {
  DateTime Function() get clock => DateTime.now;

  void onNewDay();

  // timers stand still while the device sleeps
  void onResume() {}

  late DateTime _day;
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _day = clock().startOfDay;
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _check();
        onResume();
      },
    );
    _schedule();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _midnight?.cancel();
    super.dispose();
  }

  void _schedule() {
    _midnight?.cancel();
    final now = clock();
    _midnight = Timer(now.addDays(1).difference(now), _check);
  }

  void _check() {
    _schedule();
    final today = clock().startOfDay;
    if (today == _day) return;
    _day = today;
    onNewDay();
  }
}
