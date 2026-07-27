import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:numer_app/core/data/calendar_days.dart';

import '../models/group_statistics.dart';
import 'group_service.dart';

const _firstRetry = Duration(seconds: 2);
const _maximumRetries = 5;

// the ranking of one group, for one period at a time
class LeaderboardWatch extends ChangeNotifier {
  LeaderboardWatch(
    this._groups,
    this.groupId, {
    DateTime Function() now = DateTime.now,
  }) : _now = now,
       _day = now().startOfDay {
    _lifecycle = AppLifecycleListener(onResume: _checkDay);
    _waitForMidnight();
    _listen();
  }

  final GroupService _groups;
  final String groupId;
  final DateTime Function() _now;
  final _known = <StatisticsPeriod, GroupStatistics>{};

  late final AppLifecycleListener _lifecycle;
  StreamSubscription<GroupStatistics>? _statistics;
  Timer? _midnight;
  Timer? _retry;
  int _retries = 0;
  DateTime _day;

  StatisticsPeriod _period = StatisticsPeriod.today;
  bool _failed = false;

  StatisticsPeriod get period => _period;

  DateTime get day => _day;

  // what was known last stays while the period loads again
  List<MemberStudyData>? get members => _known[_period]?.members;

  bool get hasFailed => _failed && members == null;

  void choose(StatisticsPeriod period) {
    if (period == _period) return;
    _period = period;
    retry();
  }

  void retry() {
    _retries = 0;
    _failed = false;
    _listen();
    notifyListeners();
  }

  void _listen() {
    _retry?.cancel();
    _statistics?.cancel();
    final period = _period;
    _statistics = _groups.watchGroupStatistics(groupId, period).listen((stats) {
      _retries = 0;
      _failed = false;
      _known[period] = stats;
      notifyListeners();
    }, onError: (Object _) => _onError());
  }

  // an error ends the stream, a new member may read the group a moment later
  void _onError() {
    _statistics?.cancel();
    _statistics = null;
    _failed = true;
    if (_retries < _maximumRetries) {
      _retry = Timer(_firstRetry * (1 << _retries++), _listen);
    }
    notifyListeners();
  }

  void _waitForMidnight() {
    _midnight?.cancel();
    final now = _now();
    _midnight = Timer(now.addDays(1).difference(now), _checkDay);
  }

  // timers stand still while the device sleeps, so a resume asks too
  void _checkDay() {
    _waitForMidnight();
    final today = _now().startOfDay;
    if (today == _day) {
      if (_statistics == null) retry();
      return;
    }
    _day = today;
    _known.clear();
    retry();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _midnight?.cancel();
    _retry?.cancel();
    _statistics?.cancel();
    super.dispose();
  }
}
