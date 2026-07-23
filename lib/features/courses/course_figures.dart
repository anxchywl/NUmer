import 'package:flutter/foundation.dart';

import 'package:numer_app/app/app_state.dart';

import 'course.dart';
import 'course_format.dart';
import 'course_goal.dart';

// the seconds every course row shows, read together
@immutable
class CourseFigures {
  const CourseFigures({required this.summary, required this.progress});

  // over the period the settings choose for a course
  final Map<String, int> summary;

  // today or this week, whichever the goal bar counts
  final Map<String, int> progress;

  @override
  bool operator ==(Object other) =>
      other is CourseFigures &&
      mapEquals(other.summary, summary) &&
      mapEquals(other.progress, progress);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(summary.values),
    Object.hashAllUnordered(progress.values),
  );
}

Future<CourseFigures> loadCourseFigures(AppState state) async {
  final (from, to) = state.homeSummaryBoundsNow();
  final (weekStart, weekEnd) = weekBoundsAround(
    DateTime.now(),
    state.weekStart,
  );
  final [summary, progress] = await Future.wait([
    if (state.homeSummaryRange == HomeSummaryRange.off)
      Future.value(const <String, int>{})
    else
      state.secondsByCourseBetween(from, to),
    switch (state.progressView) {
      ProgressView.off => Future.value(const <String, int>{}),
      ProgressView.week => state.secondsByCourseBetween(weekStart, weekEnd),
      ProgressView.day => Future.value({
        for (final course in state.courses)
          course.id: state.todaySecondsFor(course.id),
      }),
    },
  ]);
  return CourseFigures(summary: summary, progress: progress);
}

// null while goals are off or the course has none
int? goalSecondsShown(AppState state, Course course) {
  if (state.progressView == ProgressView.off) return null;
  final weekly = (weeklyGoalHours(state, course) * 3600).round();
  if (weekly <= 0) return null;
  return state.progressView == ProgressView.day ? (weekly / 7).round() : weekly;
}
