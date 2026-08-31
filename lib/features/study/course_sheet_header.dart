import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _target = 48.0;
const _iconSize = 20.0;
const _disabledAlpha = 0.38;

// what a grade looks like before there is one
const _sample = 'A+';

class CourseSheetHeader extends StatelessWidget {
  const CourseSheetHeader({
    super.key,
    required this.course,
    required this.isRunning,
    required this.onDelete,
    required this.onEdit,
    this.half = CourseHalf.time,
    this.letter,
    this.onSwap,
  });

  final Course course;

  // a course that is being studied is not changed under its session
  final bool isRunning;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  // the half below, its icon leads to the other one
  final CourseHalf half;

  // the grade so far
  final String? letter;

  // null where the course has only one half
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        // as wide as the two actions, so the name is centred on the sheet
        SizedBox(
          width: 2 * _target,
          child: Align(
            alignment: Alignment.centerLeft,
            child: _swap(l10n, colors),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              course.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.text.heading,
            ),
          ),
        ),
        _action(
          tooltip: l10n.editCourse,
          icon: const Icon(Icons.edit_outlined),
          color: colors.onSurfaceVariant,
          onPressed: onEdit,
        ),
        _action(
          tooltip: l10n.delete,
          icon: const Icon(Icons.delete_outline),
          color: colors.error,
          onPressed: onDelete,
        ),
      ],
    );
  }

  Widget? _swap(AppLocalizations l10n, ColorScheme colors) {
    final onSwap = this.onSwap;
    if (onSwap == null) return null;
    if (half == CourseHalf.grades) {
      return _action(
        isStart: true,
        tooltip: l10n.timerTab,
        icon: const Icon(Icons.schedule_rounded),
        color: colors.onSurfaceVariant,
        onPressed: onSwap,
      );
    }
    return _action(
      isStart: true,
      tooltip: [l10n.courseGrade, ?letter].join(', '),
      icon: _LetterIcon(letter ?? _sample),
      color: letter == null ? colors.onSurfaceVariant : colors.primary,
      onPressed: onSwap,
    );
  }

  Widget _action({
    bool isStart = false,
    required String tooltip,
    required Widget icon,
    required Color color,
    required VoidCallback onPressed,
  }) => Transform.translate(
    // the outer icons end where the rest of the sheet does
    offset: Offset((isStart ? -1 : 1) * (_target - _iconSize) / 2, 0),
    child: NumerIconAction(
      tooltip: tooltip,
      onPressed: isRunning ? null : onPressed,
      icon: IconTheme.merge(
        data: IconThemeData(
          size: _iconSize,
          color: isRunning ? color.withValues(alpha: _disabledAlpha) : color,
        ),
        child: icon,
      ),
    ),
  );
}

// a letter drawn in the size and colour of the icons beside it
class _LetterIcon extends StatelessWidget {
  const _LetterIcon(this.letter);

  final String letter;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _iconSize,
    child: FittedBox(
      child: Text(
        letter,
        textScaler: TextScaler.noScaling,
        style: context.text.heading.copyWith(
          height: 1,
          color: IconTheme.of(context).color,
        ),
      ),
    ),
  );
}
