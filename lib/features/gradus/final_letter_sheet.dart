import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import 'grade_failure.dart';
import 'grade_format.dart';
import 'grades_overview.dart';
import 'grades_store.dart';

const double _cellWidth = 56;

Future<void> showFinalLetterSheet(
  BuildContext context, {
  required String uid,
  required String courseId,
  required CourseResult? result,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final store = context.read<GradesStore>();
  final picked = await showNumerSheet<({String? letter})>(
    context,
    title: l10n.gradesFinalLetter,
    builder: (_) => _Letters(
      chosen: result != null && result.isChosen ? result.letter : null,
      // marked work outweighs a letter that carries points
      hasMarks: result?.percent != null,
    ),
  );
  if (picked == null) return;
  final kept = await store.setLetter(
    uid,
    courseId,
    picked.letter,
    newSemesterName: semesterNameOn(l10n, DateTime.now()),
  );
  if (kept || !context.mounted) return;
  showAppMessage(
    context,
    gradeFailureText(l10n, store, uid: uid, courseId: courseId),
    isError: true,
  );
}

class _Letters extends StatelessWidget {
  const _Letters({required this.chosen, required this.hasMarks});

  final String? chosen;
  final bool hasMarks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: NumerSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.lg,
      children: [
        Wrap(
          spacing: NumerSpace.sm,
          runSpacing: NumerSpace.sm,
          children: [
            for (final grade in gradusScale.grades)
              if (!hasMarks || !grade.countsTowardGpa)
                _cell(context, grade.letter),
          ],
        ),
        if (chosen != null)
          TextButton(
            onPressed: () => Navigator.pop(context, (letter: null)),
            child: Text(AppLocalizations.of(context)!.gradesRemoveLetter),
          ),
      ],
    ),
  );

  Widget _cell(BuildContext context, String letter) {
    final scheme = Theme.of(context).colorScheme;
    final isChosen = letter == chosen;
    return NumerPressable(
      selected: isChosen,
      onTap: () => Navigator.pop(context, (letter: letter)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isChosen
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(NumerRadius.md),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: _cellWidth,
            minHeight: _cellWidth,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              letter,
              style: context.text.heading.copyWith(
                color: isChosen ? scheme.onPrimaryContainer : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
