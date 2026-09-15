import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/value_row.dart';

import '../course_letter.dart';
import 'work_format.dart';
import 'work_row.dart';

// the grades half of a course, its assignments or the ways to get them
class CourseMarks extends StatelessWidget {
  const CourseMarks({
    super.key,
    required this.result,
    required this.onSyllabus,
    required this.onAdd,
    required this.onOpen,
    required this.onLetter,
  });

  // null for a course without a grade record
  final CourseResult? result;

  // null where no file can be read
  final VoidCallback? onSyllabus;
  final VoidCallback onAdd;
  final ValueChanged<WorkItem> onOpen;
  final VoidCallback onLetter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final result = this.result;
    if (result == null || result.work.isEmpty) return _empty(l10n);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _list(context, l10n, result),
    );
  }

  Widget _empty(AppLocalizations l10n) {
    final hasLetter = result?.isChosen ?? false;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.md,
      children: [
        if (hasLetter) _letter(l10n),
        if (onSyllabus case final onSyllabus?)
          _button(l10n.syllabusChoose, onSyllabus),
        _button(l10n.workAdd, onAdd),
        if (!hasLetter) _button(l10n.courseFinalGrade, onLetter),
      ],
    );
  }

  Widget _button(String label, VoidCallback onPressed) =>
      FilledButton(onPressed: onPressed, child: Text(label));

  List<Widget> _list(
    BuildContext context,
    AppLocalizations l10n,
    CourseResult result,
  ) {
    final free = freeWeight(result.work);
    final percentage = result.percentage;
    final isFinal = result.isCompleted && isFullyMarked(result.work);
    return [
      if (isFinal && percentage != null) ...[
        const SizedBox(height: NumerSpace.sm),
        CourseLetter(
          result: result,
          note: l10n.courseCompletedWith(formatPercentage(l10n, percentage)),
        ),
        const SizedBox(height: NumerSpace.xl),
        Text(l10n.workTitle, style: context.text.heading),
        const SizedBox(height: NumerSpace.xs),
      ] else if (percentage != null) ...[
        const SizedBox(height: NumerSpace.sm),
        Text(
          result.letter ?? '',
          textAlign: TextAlign.center,
          style: context.text.clock.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        Text(
          l10n.workMarked(
            formatPercentage(l10n, percentage),
            formatAmount(l10n, result.markedWeight),
          ),
          textAlign: TextAlign.center,
          style: context.text.label.copyWith(fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: NumerSpace.md),
      ],
      for (final item in result.work)
        WorkRow(key: ValueKey(item.id), item: item, onTap: () => onOpen(item)),
      if (free > 0) AddWorkRow(onTap: onAdd, free: free),
      _letter(l10n),
    ];
  }

  Widget _letter(AppLocalizations l10n) => ValueRow(
    title: l10n.courseFinalGrade,
    value: switch (result) {
      final result? when result.isChosen || result.isCompleted =>
        result.letter ?? '',
      _ => l10n.add,
    },
    onTap: onLetter,
  );
}
