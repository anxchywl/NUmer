import 'package:flutter/foundation.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/history/history.dart';

const _latest = 3;

@immutable
class StudyWeek {
  const StudyWeek({required this.start, required this.days});

  final DateTime start;

  // seconds of each day, later days are zero
  final List<int> days;

  int get total => days.fold(0, (total, seconds) => total + seconds);

  int todayIndex(DateTime now) => now.calendarDaysSince(start);

  @override
  bool operator ==(Object other) =>
      other is StudyWeek &&
      other.start == start &&
      listEquals(other.days, days);

  @override
  int get hashCode => Object.hash(start, Object.hashAll(days));
}

// what the root shows from storage, read together
@immutable
class StudyOverview {
  const StudyOverview({
    required this.latest,
    required this.week,
    required this.hasHabits,
  });

  // the newest sessions, empty for an account that never studied
  final StudySessions latest;
  final StudyWeek week;

  // the statistics screen shows them too, archived ones not
  final bool hasHabits;

  @override
  bool operator ==(Object other) =>
      other is StudyOverview &&
      other.latest == latest &&
      other.week == week &&
      other.hasHabits == hasHabits;

  @override
  int get hashCode => Object.hash(latest, week, hasHabits);
}

// the week counts what the statistics screen counts
Future<StudyOverview> loadStudyOverview(AppState state, DateTime now) async {
  final known = {for (final course in state.courses) course.id};
  final (start, _) = weekBoundsAround(now, state.weekStart);
  final hasHabits = Storage.getActiveHabitsFromCache().isNotEmpty;
  final (sessions, days) = await (
    loadSessions(),
    Storage.dailySeries(start, 7),
  ).wait;
  return StudyOverview(
    hasHabits: hasHabits,
    latest: StudySessions(sessions.list.take(_latest).toList()),
    week: StudyWeek(
      start: start,
      days: [
        for (final day in days)
          [
            for (final MapEntry(key: id, value: seconds) in day.entries)
              if (known.contains(id)) seconds,
          ].fold(0, (total, seconds) => total + seconds),
      ],
    ),
  );
}
