import 'package:flutter/foundation.dart';

enum Range { week, month, year }

// a day, or a month in the year range
@immutable
class StatsBar {
  const StatsBar(this.date, this.seconds);

  final DateTime date;
  final int seconds;

  @override
  bool operator ==(Object other) =>
      other is StatsBar && other.date == date && other.seconds == seconds;

  @override
  int get hashCode => Object.hash(date, seconds);
}

@immutable
class StatsPeriod {
  const StatsPeriod({
    required this.range,
    required this.shift,
    required this.start,
    required this.end,
    required this.bars,
    required this.byCourse,
    required this.previous,
    required this.isFirst,
    required this.averageDay,
    required this.bestDay,
  });

  final Range range;

  // zero is the running period, one less for each step back
  final int shift;
  final DateTime start;
  final DateTime end;
  final List<StatsBar> bars;
  final Map<String, int> byCourse;

  // the period before, up to the same moment while this one still runs
  final int previous;

  // nothing was studied before it
  final bool isFirst;

  // over the days that have come, also those without study
  final int averageDay;
  final StatsBar? bestDay;

  int get total => bars.fold(0, (total, bar) => total + bar.seconds);

  @override
  bool operator ==(Object other) =>
      other is StatsPeriod &&
      other.range == range &&
      other.shift == shift &&
      other.start == start &&
      other.end == end &&
      listEquals(other.bars, bars) &&
      mapEquals(other.byCourse, byCourse) &&
      other.previous == previous &&
      other.isFirst == isFirst &&
      other.averageDay == averageDay &&
      other.bestDay == bestDay;

  @override
  int get hashCode => Object.hash(
    range,
    shift,
    start,
    end,
    Object.hashAll(bars),
    previous,
    isFirst,
    averageDay,
    bestDay,
  );
}

class HabitStatsResult {
  final int required;
  final int completed;
  final int notCompleted;
  final double completionRate;

  const HabitStatsResult(
    this.required,
    this.completed,
    this.notCompleted,
    this.completionRate,
  );
}
