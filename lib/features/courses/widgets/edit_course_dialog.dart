import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../course.dart';
import 'course_sheet.dart';

Future<void> showEditCourseDialog(BuildContext context, Course course) {
  final state = context.read<AppState>();
  Course live() =>
      state.courses.firstWhere((c) => c.id == course.id, orElse: () => course);
  bool hasGrades() => GradeStorage.hasCourseGrade(course.id);
  final opened = live();
  return showNumerFormSheet<void>(
    context,
    builder: (context) => CourseSheet(
      title: AppLocalizations.of(context)!.editCourse,
      name: opened.name,
      color: opened.color,
      credits: opened.credits ?? 0,
      hasGrades: hasGrades,
      onSave: (draft) {
        // a grade may have come from another device while the sheet was open
        final losesGrades = draft.credits == 0 && hasGrades();
        return state.updateCourse(
          live().copyWith(
            name: draft.name,
            colorValue: draft.color.toARGB32(),
            credits: losesGrades ? null : draft.credits,
          ),
        );
      },
    ),
  );
}
