import 'package:flutter/foundation.dart';

const weekFaceWeeks = 13;

typedef TopCourse = ({String name, int seconds});

@immutable
class WeekFaceData {
  const WeekFaceData({
    required this.start,
    required this.days,
    required this.today,
    required this.lastWeekSoFar,
    this.topCourse,
  });

  // the first of thirteen whole weeks, the last one holds today
  final DateTime start;

  // seconds of every day from the start, later days of this week are zero
  final List<int> days;

  // the place of today in days
  final int today;

  // seconds of last week up to the same weekday and time of day
  final int lastWeekSoFar;
  final TopCourse? topCourse;

  List<int> get thisWeek => days.sublist(days.length - 7);

  int get todayOfWeek => today - (days.length - 7);

  int get total => _sum(thisWeek);

  // null when neither week has study to compare
  int? get difference =>
      total == 0 && lastWeekSoFar == 0 ? null : total - lastWeekSoFar;

  bool get isFresh => days.every((seconds) => seconds == 0);

  // the earlier of two equal days, null in a week without study
  int? get bestDay {
    if (total == 0) return null;
    var best = 0;
    for (final (index, seconds) in thisWeek.indexed) {
      if (seconds > thisWeek[best]) best = index;
    }
    return best;
  }

  static int _sum(List<int> days) =>
      days.fold(0, (total, seconds) => total + seconds);
}
