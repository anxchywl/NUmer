import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';

import 'course_timer_card.dart';

// to be removed with its callers and setCourseSheetOpen once a course opens as a page
Future<void> showCourseTimeSheet(BuildContext context, Course course) {
  final state = context.read<AppState>()..setCourseSheetOpen(true);
  return showNumerSheet<void>(
    context,
    title: course.name,
    builder: (_) => CourseTimerCard(course: course),
  ).whenComplete(() => state.setCourseSheetOpen(false));
}
