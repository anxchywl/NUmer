import 'package:flutter/foundation.dart';

enum Range { week, month, year }

// a day, or a month in the year range
@immutable
class StatsBar {
  const StatsBar(this.date, this.byCourse);

  final DateTime date;

  // only courses with study
  final Map<String, int> byCourse;

  int get seconds => byCourse.values.fold(0, (total, value) => total + value);

  @override
  bool operator ==(Object other) =>
      other is StatsBar &&
      other.date == date &&
      mapEquals(other.byCourse, byCourse);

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
    required this.previous,
    required this.isFirst,
  });

  final Range range;

  // zero is the running period, one less for each step back
  final int shift;
  final DateTime start;
  final DateTime end;
  final List<StatsBar> bars;

  // the period before, up to the same moment while this one still runs
  final int previous;

  // nothing was studied before it
  final bool isFirst;

  int get total => bars.fold(0, (total, bar) => total + bar.seconds);

  Map<String, int> get byCourse => addByCourse(bars.map((bar) => bar.byCourse));

  @override
  bool operator ==(Object other) =>
      other is StatsPeriod &&
      other.range == range &&
      other.shift == shift &&
      other.start == start &&
      other.end == end &&
      listEquals(other.bars, bars) &&
      other.previous == previous &&
      other.isFirst == isFirst;

  @override
  int get hashCode => Object.hash(
    range,
    shift,
    start,
    end,
    Object.hashAll(bars),
    previous,
    isFirst,
  );
}

Map<String, int> addByCourse(Iterable<Map<String, int>> parts) {
  final sum = <String, int>{};
  for (final part in parts) {
    for (final MapEntry(key: id, value: seconds) in part.entries) {
      sum[id] = (sum[id] ?? 0) + seconds;
    }
  }
  return sum;
}
