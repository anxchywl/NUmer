import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

class GpaScreen extends StatelessWidget {
  const GpaScreen({
    super.key,
    required this.onOpenCourse,
    required this.onEditSemesters,
  });

  final void Function(BuildContext context, String courseId) onOpenCourse;

  // opens the gradus module, which owns semesters and the syllabus import
  final void Function(BuildContext context) onEditSemesters;

  @override
  Widget build(BuildContext context) => NumerModuleScaffold(
    title: AppLocalizations.of(context)!.moduleGradusTitle,
    body: const SizedBox.shrink(),
  );
}
