import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/choice_row.dart';

// the semesters a course can belong to, saved with the form behind it
class CourseSemester extends StatelessWidget {
  const CourseSemester({
    super.key,
    required this.semesters,
    required this.chosen,
    required this.onPick,
    required this.onBack,
  });

  final List<SemesterResult> semesters;
  final String? chosen;
  final ValueChanged<String> onPick;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSheetBar(title: l10n.homeGpaSemester, onBack: onBack),
        const SizedBox(height: NumerSpace.md),
        for (final semester in semesters)
          ChoiceRow(
            label: semesterTitle(l10n, semester),
            isChosen: semester.id == chosen,
            onTap: () {
              NumerFeedback.play(NumerTouch.pick);
              onPick(semester.id);
            },
          ),
      ],
    );
  }
}

// its name, null without another one to choose
String? semesterChoice(
  BuildContext context,
  GradesOverview? grades,
  String? id,
) {
  if (grades == null || grades.semesters.length < 2) return null;
  final semester = grades.semesters.where((s) => s.id == id).firstOrNull;
  if (semester == null) return null;
  return semesterTitle(AppLocalizations.of(context)!, semester);
}
