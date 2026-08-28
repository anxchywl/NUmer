import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'course_sheet.dart';

// a new course begins with its timer or its grades, the sheet turns into it
Future<void> addCourse(
  BuildContext context, {
  Future<void> Function(String id)? onAdded,
}) {
  final l10n = AppLocalizations.of(context)!;
  final store = context.read<GradesStore>();
  final uid = readGradesUid(context);
  CourseStart start(String label, CourseHalf half) => (
    label: label,
    // what is remembered is there at once, the write may finish later
    onChosen: (id) => unawaited(store.setHalf(uid, id, half)),
  );
  return showAddCourseSheet(
    context,
    onAdded: onAdded,
    next: (course) => CourseSheet(course: course),
    starts: [
      if (readHasGrades(context)) ...[
        start(l10n.courseTrackTime, CourseHalf.time),
        start(l10n.courseSetUpGrades, CourseHalf.grades),
      ],
    ],
  );
}
