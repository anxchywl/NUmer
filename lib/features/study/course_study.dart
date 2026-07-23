import 'package:flutter/foundation.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/history/history.dart';

@immutable
class CourseStudy {
  const CourseStudy({required this.sessions, required this.weekSeconds});

  final StudySessions sessions;
  final int weekSeconds;

  @override
  bool operator ==(Object other) =>
      other is CourseStudy &&
      other.sessions == sessions &&
      other.weekSeconds == weekSeconds;

  @override
  int get hashCode => Object.hash(sessions, weekSeconds);
}

Future<CourseStudy> loadCourseStudy(
  AppState state,
  String courseId,
  DateTime now,
) async {
  final (start, end) = weekBoundsAround(now, state.weekStart);
  final (sessions, week) = await (
    loadSessions(courseId: courseId),
    Storage.secondsByCourseBetween(start, end),
  ).wait;
  return CourseStudy(sessions: sessions, weekSeconds: week[courseId] ?? 0);
}
