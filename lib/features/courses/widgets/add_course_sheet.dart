import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../course.dart';
import '../course_format.dart';
import 'course_sheet.dart';

Future<void> showAddCourseSheet(
  BuildContext context, {
  Future<void> Function(String id)? onAdded,
}) => showNumerFormSheet<void>(
  context,
  builder: (_) => AddCourseSheet(onAdded: onAdded),
);

class AddCourseSheet extends StatelessWidget {
  const AddCourseSheet({super.key, this.onAdded});

  final Future<void> Function(String id)? onAdded;

  @override
  Widget build(BuildContext context) => CourseSheet(
    title: AppLocalizations.of(context)!.addCourse,
    color: courseColorChoices.first,
    asksLevel: true,
    onSave: (draft) async {
      final course = _course(draft);
      await context.read<AppState>().addCourse(course);
      await onAdded?.call(course.id);
    },
  );

  Course _course(CourseDraft draft) {
    final credits = draft.credits ?? 0;
    return Course(
      id: '${DateTime.now().millisecondsSinceEpoch}_${math.Random().nextInt(9999)}',
      name: draft.name,
      day: 'Mon',
      start: '09:00',
      end: '10:00',
      colorValue: draft.color.toARGB32(),
      credits: credits > 0 ? credits : null,
      expLevel: credits > 0 ? draft.level : null,
    );
  }
}
