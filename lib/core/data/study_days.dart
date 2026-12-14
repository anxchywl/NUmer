import 'dart:math';

import 'calendar_days.dart';
import 'entities/entities.dart';

DateTime _localTime(int utcMs) =>
    DateTime.fromMillisecondsSinceEpoch(utcMs, isUtc: true).toLocal();

typedef DayPart = ({DateTime start, DateTime end});

// the time cut at each local midnight it crosses
List<DayPart> splitByDay(DateTime start, DateTime end) {
  final parts = <DayPart>[];
  var from = start.toLocal();
  while (from.isBefore(end)) {
    final midnight = from.addDays(1);
    final to = end.isBefore(midnight) ? end : midnight;
    parts.add((start: from, end: to));
    from = to;
  }
  return parts;
}

// seconds per course for each local day, a session over midnight is split
List<Map<String, int>> dailyCourseSeconds(
  Iterable<LocalSession> sessions,
  DateTime start,
  int days,
) {
  final first = start.startOfDay;
  final afterLast = first.addDays(max(0, days));
  final buckets = List.generate(max(0, days), (_) => <String, int>{});
  for (final session in sessions) {
    var from = _localTime(session.startUtcMs);
    var to = _localTime(session.endUtcMs);
    if (from.isBefore(first)) from = first;
    if (to.isAfter(afterLast)) to = afterLast;
    while (from.isBefore(to)) {
      final nextDay = from.addDays(1);
      final segmentEnd = to.isBefore(nextDay) ? to : nextDay;
      final seconds = segmentEnd.difference(from).inSeconds;
      if (seconds > 0) {
        buckets[from.calendarDaysSince(first)].update(
          session.courseId,
          (value) => value + seconds,
          ifAbsent: () => seconds,
        );
      }
      from = nextDay;
    }
  }
  return buckets;
}
