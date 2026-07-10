import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/courses/courses.dart';

import '../models/stats_models.dart';

// nothing was recorded before the first version
final statsMinDate = DateTime(2025);

Future<StatsPeriod> loadStats({
  required Range range,
  required int shift,
  required WeekStart weekStart,
  required Set<String> courseIds,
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

  int known(Map<String, int> seconds) => [
    for (final MapEntry(key: id, :value) in seconds.entries)
      if (courseIds.contains(id)) value,
  ].fold(0, (total, value) => total + value);

  final days = [
    for (final (index, seconds) in series.indexed)
      StatsBar(start.addDays(index), known(seconds)),
  ];
  final byCourse = <String, int>{};
  for (final day in series) {
    for (final MapEntry(key: id, value: seconds) in day.entries) {
      if (seconds <= 0 || !courseIds.contains(id)) continue;
      byCourse[id] = (byCourse[id] ?? 0) + seconds;
    }
  }
  final daysSoFar = shift == 0 ? now.calendarDaysSince(start) + 1 : dayCount;
  final total = days.fold(0, (total, day) => total + day.seconds);
  return StatsPeriod(
    range: range,
    shift: shift,
    start: start,
    end: end,
    bars: range == Range.year ? _months(days) : days,
    byCourse: byCourse,
    previous: known(previous),
    isFirst: known(earlier) == 0,
    averageDay: total ~/ daysSoFar,
    bestDay: _best(days),
  );
}

List<StatsBar> _months(List<StatsBar> days) => [
  for (var month = 1; month <= 12; month++)
    StatsBar(
      DateTime(days.first.date.year, month),
      days
          .where((day) => day.date.month == month)
          .fold(0, (total, day) => total + day.seconds),
    ),
];

// the earlier of two equal days, null without study
StatsBar? _best(List<StatsBar> days) {
  StatsBar? best;
  for (final day in days) {
    if (day.seconds > (best?.seconds ?? 0)) best = day;
  }
  return best;
}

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
