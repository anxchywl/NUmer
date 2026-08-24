import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'study_grades.dart';

// a completed course shows its letter where its timer was
class CourseGrade extends StatelessWidget {
  const CourseGrade({
    super.key,
    required this.result,
    required this.onChange,
    required this.onRemove,
  });

  final CourseResult result;
  final VoidCallback? onChange;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = pointsOf(l10n, result);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NumerSpace.xl),
        Text(
          result.letter ?? '',
          textAlign: TextAlign.center,
          style: context.text.clock.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        if (points.isNotEmpty)
          Text(
            points,
            textAlign: TextAlign.center,
            style: context.text.figureSmall,
          ),
        const SizedBox(height: NumerSpace.xs),
        Text(
          l10n.courseCompleted,
          textAlign: TextAlign.center,
          style: context.text.label.copyWith(fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: NumerSpace.xxl),
        Row(
          spacing: NumerSpace.sm,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: onChange,
                child: _word(l10n.courseChangeGrade),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: onRemove,
                child: _word(l10n.courseRemoveGrade),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _word(String text) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

const _columns = 4;
const _cellHeight = 60.0;
const _arrowSize = 28.0;

// the letters a course can end with, one tap saves
class GradeLetters extends StatelessWidget {
  const GradeLetters({
    super.key,
    required this.result,
    required this.onPick,
    required this.onRemove,
    required this.onBack,
  });

  // null for a course without a grade record
  final CourseResult? result;
  final ValueChanged<String> onPick;

  // null without a chosen letter
  final VoidCallback? onRemove;
  final VoidCallback onBack;

  // marked work outweighs any other letter with points
  bool _isOpen(({String letter, double? points}) grade) =>
      grade.points == null ||
      !(result?.hasMarks ?? false) ||
      grade.letter == result?.letter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grades = finalLetters();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.lg,
      children: [
        Row(
          children: [
            Transform.translate(
              offset: const Offset(-(48 - _arrowSize) / 2, 0),
              child: NumerIconAction(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
                icon: Icon(
                  Icons.arrow_back_rounded,
                  size: _arrowSize,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.courseGrade,
                  textAlign: TextAlign.center,
                  style: context.text.figureSmall,
                ),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
        _grid(context, l10n, [
          for (final grade in grades)
            if (grade.points != null) grade,
        ]),
        _grid(context, l10n, [
          for (final grade in grades)
            if (grade.points == null) grade,
        ]),
        if (onRemove != null)
          Center(
            child: TextButton(
              onPressed: onRemove,
              child: Text(l10n.courseRemoveGrade),
            ),
          ),
      ],
    );
  }

  Widget _grid(
    BuildContext context,
    AppLocalizations l10n,
    List<({String letter, double? points})> grades,
  ) => LayoutBuilder(
    builder: (context, box) {
      final width = (box.maxWidth - NumerSpace.sm * (_columns - 1)) / _columns;
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: NumerSpace.sm,
        runSpacing: NumerSpace.sm,
        children: [
          for (final grade in grades)
            SizedBox(width: width, child: _cell(context, l10n, grade)),
        ],
      );
    },
  );

  Widget _cell(
    BuildContext context,
    AppLocalizations l10n,
    ({String letter, double? points}) grade,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isChosen =
        (result?.isChosen ?? false) && grade.letter == result?.letter;
    final isOpen = _isOpen(grade);
    final ink = isChosen ? scheme.onPrimaryContainer : scheme.onSurface;
    final points = grade.points;
    return NumerPressable(
      selected: isChosen,
      onTap: isOpen ? () => onPick(grade.letter) : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: _cellHeight),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: (isChosen ? scheme.primaryContainer : scheme.surfaceContainer)
              .withValues(alpha: isOpen ? 1 : 0.5),
          borderRadius: BorderRadius.circular(NumerRadius.field),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              grade.letter,
              style: context.text.heading.copyWith(
                color: ink.withValues(alpha: isOpen ? 1 : 0.38),
              ),
            ),
            if (points != null)
              Text(
                formatGpa(l10n.localeName, points),
                style: context.text.label.copyWith(
                  fontWeight: FontWeight.w400,
                  color: isOpen
                      ? null
                      : scheme.onSurfaceVariant.withValues(alpha: 0.38),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
