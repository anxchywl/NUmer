import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/history/history.dart';

// more bars than this no longer fit beside the figure
const _mostBars = 9;

// the study of the courses of one semester, from the first session to the last
@immutable
class SemesterStudy {
  const SemesterStudy({required this.byCourse, required this.bars});

  factory SemesterStudy.of(StudySessions sessions, Set<String> courseIds) {
    final own = [
      for (final session in sessions.list)
        if (courseIds.contains(session.courseId)) session,
    ];
    final byCourse = <String, int>{};
    for (final StudySession(:courseId, :seconds) in own) {
      byCourse[courseId] = (byCourse[courseId] ?? 0) + seconds;
    }
    if (own.isEmpty) return SemesterStudy(byCourse: byCourse, bars: const []);

    // the list is newest first
    final start = own.last.day;
    final weeks = own.first.day.calendarDaysSince(start) ~/ 7 + 1;
    final weeksInBar = (weeks / _mostBars).ceil();
    final bars = List.filled((weeks / weeksInBar).ceil(), 0);
    for (final session in own) {
      final week = session.day.calendarDaysSince(start) ~/ 7;
      bars[week ~/ weeksInBar] += session.seconds;
    }
    return SemesterStudy(byCourse: byCourse, bars: bars);
  }

  final Map<String, int> byCourse;
  final List<int> bars;

  int get total => byCourse.values.fold(0, (total, seconds) => total + seconds);
}
