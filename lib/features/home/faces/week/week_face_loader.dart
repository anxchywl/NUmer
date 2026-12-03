import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/courses/courses.dart';

import 'week_face_data.dart';

// the calendar week and the course filter are those of the statistics screen
Future<WeekFaceData> loadWeekFace(
  AppState state,
  DateTime now, {
  Set<String> earlier = const {},
}) async {
  final names = {
    for (final course in state.courses)
      if (!earlier.contains(course.id))
        course.id: courseNameWithoutParentheses(course.name),
  };
  final (thisWeek, _) = weekBoundsAround(now, state.weekStart);
  final start = thisWeek.addDays(-7 * (weekFaceWeeks - 1));
  // both read before the first wait, storage may close during it
  final (series, lastWeek) = await (
    state.dailySeries(start, weekFaceWeeks * 7),
    state.secondsByCourseBetween(thisWeek.addDays(-7), _weekBefore(now)),
  ).wait;
  final byCourse = <String, int>{};
  final days = <int>[];
  for (final (index, day) in series.indexed) {
    var total = 0;
    for (final MapEntry(key: id, value: seconds) in day.entries) {
      if (!names.containsKey(id)) continue;
      total += seconds;
      if (index >= series.length - 7) {
        byCourse[id] = (byCourse[id] ?? 0) + seconds;
      }
    }
    days.add(total);
  }
  return WeekFaceData(
    start: start,
    days: days,
    today: days.length - 7 + now.calendarDaysSince(thisWeek),
    lastWeekSoFar: [
      for (final MapEntry(key: id, value: seconds) in lastWeek.entries)
        if (names.containsKey(id)) seconds,
    ].fold(0, (total, seconds) => total + seconds),
    topCourse: _topOf(byCourse, names),
  );
}

// the same time on the clock, also across a clock change
DateTime _weekBefore(DateTime now) => DateTime(
  now.year,
  now.month,
  now.day - 7,
  now.hour,
  now.minute,
  now.second,
);

TopCourse? _topOf(Map<String, int> seconds, Map<String, String> names) {
  TopCourse? top;
  for (final MapEntry(key: id, value: name) in names.entries) {
    final studied = seconds[id] ?? 0;
    if (studied > (top?.seconds ?? 0)) top = (name: name, seconds: studied);
  }
  return top;
}
