import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/gradus/gradus.dart';

import 'course_sheet.dart';

Future<void> openGpaPage(
  BuildContext context, {
  required void Function(BuildContext context) onEditSemesters,
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    builder: (context) => Theme(
      // the title stands by the arrow as on the other pages of this tab
      data: Theme.of(context).copyWith(
        appBarTheme: Theme.of(context).appBarTheme.copyWith(titleSpacing: 0),
      ),
      child: GpaScreen(
        onOpenCourse: _openCourse,
        onEditSemesters: onEditSemesters,
      ),
    ),
  ),
);

void _openCourse(BuildContext context, String courseId) {
  final course = context
      .read<AppState>()
      .courses
      .where((course) => course.id == courseId)
      .firstOrNull;
  if (course != null) openCourseGradesSheet(context, course);
}
