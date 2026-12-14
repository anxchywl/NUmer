import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/courses/courses.dart';

import '../models/stats_models.dart';

// nothing was recorded before the first version
final statsMinDate = DateTime(2025);

Future<StatsPeriod> loadStats({
  required Range range,
  required int shift,
  required WeekStart weekStart,
  required bool Function(String courseId) includes,
  required DateTime now,
}) async {
  final (start, end) = rangeBounds(now, range, shift, weekStart);
  final (before, _) = rangeBounds(now, range, shift - 1, weekStart);
  final dayCount = end.calendarDaysSince(start);
  // all read before the first wait, storage may close during it
  final (series, previous, earlier) = await (
    Storage.dailySeries(start, dayCount),
    Storage.secondsByCourseBetween(
      before,
      shift == 0 ? _sameMoment(now, range, before, start) : start,
    ),
    Storage.secondsByCourseBetween(DateTime(1970), start),
  ).wait;

  Map<String, int> included(Map<String, int> seconds) => {
    for (final MapEntry(key: id, :value) in seconds.entries)
      if (value > 0 && includes(id)) id: value,
  };
  int total(Map<String, int> seconds) =>
      included(seconds).values.fold(0, (total, value) => total + value);

  final days = [
    for (final (index, seconds) in series.indexed)
      StatsBar(start.addDays(index), included(seconds)),
  ];
  return StatsPeriod(
    range: range,
    shift: shift,
    start: start,
    end: end,
    bars: range == Range.year ? _months(days) : days,
    previous: total(previous),
    isFirst: total(earlier) == 0,
  );
}

List<StatsBar> _months(List<StatsBar> days) => [
  for (var month = 1; month <= 12; month++)
    StatsBar(
      DateTime(days.first.date.year, month),
      addByCourse([
        for (final day in days)
          if (day.date.month == month) day.byCourse,
      ]),
    ),
];

// where the period before stood at this moment, a shorter month ends with it
DateTime _sameMoment(
  DateTime now,
  Range range,
  DateTime before,
  DateTime start,
) {
  final (month, day) = range == Range.year
      ? (now.month, now.day)
      : (before.month, before.day + now.calendarDaysSince(start));
  final moment = DateTime(
    before.year,
    month,
    day,
    now.hour,
    now.minute,
    now.second,
  );
  return moment.isAfter(start) ? start : moment;
}

// 0 is the period of now, the day may not lie ahead
int shiftTo(DateTime day, DateTime now, Range range, WeekStart weekStart) {
  if (!day.isBefore(now)) return 0;
  return switch (range) {
    Range.week =>
      weekBoundsAround(
            day,
            weekStart,
          ).$1.calendarDaysSince(weekBoundsAround(now, weekStart).$1) ~/
          7,
    Range.month => (day.year - now.year) * 12 + day.month - now.month,
    Range.year => day.year - now.year,
  };
}

(DateTime, DateTime) rangeBounds(
  DateTime base,
  Range range,
  int shift,
  WeekStart weekStart,
) {
  switch (range) {
    case Range.week:
      final (thisWeek, _) = weekBoundsAround(base, weekStart);
      final start = thisWeek.addDays(7 * shift);
      return (start, start.addDays(7));
    case Range.month:
      return (
        DateTime(base.year, base.month + shift),
        DateTime(base.year, base.month + shift + 1),
      );
    case Range.year:
      return (DateTime(base.year + shift), DateTime(base.year + shift + 1));
  }
}
