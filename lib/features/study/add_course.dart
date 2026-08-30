import 'package:flutter/material.dart';

import 'package:numer_app/features/courses/courses.dart';

import 'course_sheet.dart';

// the sheet turns into the new course, which begins with its timer
Future<void> addCourse(
  BuildContext context, {
  Future<void> Function(String id)? onAdded,
}) => showAddCourseSheet(
  context,
  onAdded: onAdded,
  next: (course) => CourseSheet(course: course),
);
