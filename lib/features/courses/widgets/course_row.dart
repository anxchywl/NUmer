import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../course.dart';

const _sidePadding = 18.0;
const _dotSize = 44.0;
const _checkSize = 28.0;
const _ring = 3.0;
const _openTint = 0.18;

// large text shrinks here before it squeezes the name
const _endWidth = 104.0;

// the grade at the end of a row, the points stay empty for a letter without any
typedef CourseMark = ({String letter, String points, bool isCompleted});

class CourseRow extends StatelessWidget {
  const CourseRow({
    super.key,
    required this.course,
    required this.onOpen,
    this.mark,
    this.unmarked,
  });

  final Course course;
  final VoidCallback onOpen;
  final CourseMark? mark;

  // stands in the place of the grade while there is none
  final String? unmarked;

  bool get _isCompleted => mark?.isCompleted ?? false;

  String? _credits(AppLocalizations l10n) {
    final credits = course.credits ?? 0;
    if (credits <= 0) return null;
    return l10n.homeGpaCredits(
      credits,
      NumberFormat.decimalPattern(l10n.localeName).format(credits),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final credits = _credits(l10n);
    return NumerPressable(
      onTap: onOpen,
      style: NumerPressStyle.tile,
      semanticLabel: [
        course.name,
        ?credits,
        if (mark case final mark?) ...[mark.letter, mark.points] else ?unmarked,
        if (_isCompleted) l10n.courseCompleted,
      ].where((part) => part.isNotEmpty).join(', '),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _sidePadding,
          vertical: 13,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _dotSize),
          child: Row(
            spacing: 14,
            children: [
              _dot(context),
              Expanded(child: _name(context, credits)),
              if (_end(context) case final end?)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _endWidth),
                  child: FittedBox(fit: BoxFit.scaleDown, child: end),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // a ring while the course goes on, full with a check once it is completed
  Widget _dot(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shade = ThemeData.estimateBrightnessForColor(course.color);
    final duration = NumerMotion.of(context, NumerMotion.base);
    return AnimatedContainer(
      duration: duration,
      width: _dotSize,
      height: _dotSize,
      decoration: BoxDecoration(
        color: _isCompleted
            ? course.color
            : course.color.withValues(alpha: _openTint),
        border: Border.all(color: course.color, width: _ring),
        shape: BoxShape.circle,
      ),
      child: AnimatedScale(
        scale: _isCompleted ? 1 : 0,
        duration: duration,
        curve: NumerMotion.enter,
        child: Icon(
          Icons.check_rounded,
          size: _checkSize,
          color: shade == scheme.brightness ? scheme.onSurface : scheme.surface,
        ),
      ),
    );
  }

  Widget _name(BuildContext context, String? credits) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        course.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.text.rowTitle.copyWith(
          fontWeight: context.text.itemStrong.fontWeight,
          height: 22 / 16,
          letterSpacing: 0,
        ),
      ),
      Wrap(
        spacing: NumerSpace.sm,
        children: [
          if (_isCompleted)
            Text(
              AppLocalizations.of(context)!.courseCompleted,
              style: context.text.labelStrong.copyWith(
                color: Theme.of(context).extension<NumerColors>()!.success,
              ),
            ),
          if (credits != null) Text(credits, style: _quiet(context)),
        ],
      ),
    ],
  );

  Widget? _end(BuildContext context) {
    final mark = this.mark;
    if (mark == null) {
      final unmarked = this.unmarked;
      return unmarked == null ? null : Text(unmarked, style: _quiet(context));
    }
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          mark.letter,
          style: context.text.heading.copyWith(
            // a letter that can still change is quieter than a final one
            color: mark.isCompleted ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        if (mark.points.isNotEmpty) Text(mark.points, style: _quiet(context)),
      ],
    );
  }

  TextStyle _quiet(BuildContext context) =>
      context.text.label.copyWith(fontWeight: FontWeight.w400);
}
