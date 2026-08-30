import 'package:flutter/material.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/shared/widgets/sheet_frame.dart';
import 'package:numer_app/shared/widgets/sheet_morph.dart';
import 'package:numer_ui/numer_ui.dart';

// the edit form in a sheet of its own, in the app a course sheet turns into it
Future<void> showEditForm(BuildContext context, Course course) =>
    showNumerFormSheet<void>(
      context,
      builder: (context) => SheetFrame(
        child: SheetMorph(
          child: EditCourseForm(
            course: course,
            onGoal: (_) {},
            onBack: () => Navigator.pop(context),
            onSaved: () => Navigator.pop(context),
          ),
        ),
      ),
    );
