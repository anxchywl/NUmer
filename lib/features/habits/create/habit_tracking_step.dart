import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../models/habit.dart';
import 'habit_form.dart';
import 'habit_form_parts.dart';
import 'habit_time_boxes.dart';

String habitTypeName(AppLocalizations l10n, HabitType type) => switch (type) {
  HabitType.yesNo => l10n.habitYesNo,
  HabitType.numeric => l10n.habitNumeric,
  HabitType.time => l10n.habitTime,
};

class HabitTrackingStep extends StatelessWidget {
  const HabitTrackingStep({
    super.key,
    required this.form,
    required this.focus,
    required this.courses,
  });

  final HabitForm form;
  final NumerSheetFocusMode focus;
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!focus.hidesChrome) ...[
          HabitChoices(
            children: [
              for (final type in HabitType.values)
                HabitChoice(
                  label: habitTypeName(l10n, type),
                  isSelected: type == form.type,
                  onTap: () => form.change(() => form.type = type),
                ),
            ],
          ),
          HabitHint(switch (form.type) {
            HabitType.yesNo => l10n.habitTrackingYesNoDescription,
            HabitType.numeric => l10n.habitTrackingNumericDescription,
            HabitType.time => l10n.habitTrackingTimeDescription,
          }),
        ],
        // keyed, what folds away around a field may not rebuild it
        HabitGoalFields(key: const ValueKey('goal'), form: form, focus: focus),
        if (!focus.hidesChrome)
          HabitCourseChoices(form: form, courses: courses),
      ],
    );
  }
}

// how much a day asks for, a habit that is only done or not has none
class HabitGoalFields extends StatelessWidget {
  const HabitGoalFields({super.key, required this.form, required this.focus});

  final HabitForm form;
  final NumerSheetFocusMode focus;

  @override
  Widget build(BuildContext context) {
    if (form.type == HabitType.yesNo) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!focus.hidesChrome) ...[
          _comparators(l10n),
          const SizedBox(height: NumerSpace.sm),
        ],
        if (form.type == HabitType.numeric)
          _numbers(l10n)
        else if (!focus.hidesChrome)
          HabitTimeBoxes(
            seconds: form.seconds,
            onChanged: (value) => form.change(() => form.seconds = value),
          ),
        if (!focus.hidesChrome)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NumerSpace.md),
            child: Text(
              l10n.habitPerDay,
              textAlign: TextAlign.center,
              style: context.text.label,
            ),
          ),
      ],
    );
  }

  Widget _comparators(AppLocalizations l10n) => HabitChoices(
    children: [
      for (final (comparator, label) in [
        (HabitComparator.atLeast, l10n.habitComparatorAtLeast),
        (HabitComparator.lessThan, l10n.habitComparatorLessThan),
        (HabitComparator.exactly, l10n.habitComparatorExactly),
      ])
        HabitChoice(
          label: label,
          isSelected: comparator == form.comparator,
          onTap: () => form.change(() => form.comparator = comparator),
        ),
    ],
  );

  Widget _numbers(AppLocalizations l10n) => Row(
    key: const ValueKey('numbers'),
    children: [
      if (!focus.hides('target'))
        Expanded(
          key: const ValueKey('target'),
          child: HabitField(
            key: const ValueKey('habit_value_input'),
            controller: form.target,
            focusNode: focus.nodeFor('target'),
            hint: l10n.habitValueLabel,
            isNumber: true,
            onChanged: form.clampTarget,
            onNext: () => focus.moveTo('unit'),
          ),
        ),
      if (!focus.hidesChrome) const SizedBox(width: NumerSpace.md),
      if (!focus.hides('unit'))
        Expanded(
          key: const ValueKey('unit'),
          child: HabitField(
            key: const ValueKey('habit_unit_input'),
            controller: form.unit,
            focusNode: focus.nodeFor('unit'),
            hint: l10n.habitUnitLabel,
            label: l10n.habitUnitHint,
            formatters: [
              LengthLimitingTextInputFormatter(16),
              ...habitNameFormatters.skip(1),
            ],
          ),
        ),
    ],
  );
}

// studying a chosen course counts for the habit, a plain number cannot follow it
class HabitCourseChoices extends StatelessWidget {
  const HabitCourseChoices({
    super.key,
    required this.form,
    required this.courses,
  });

  final HabitForm form;
  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty || form.type == HabitType.numeric) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NumerSpace.sm),
        Text(
          l10n.habitConnectCourse,
          style: context.text.itemStrong.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        Text(l10n.habitCourseSyncHint, style: context.text.label),
        const SizedBox(height: NumerSpace.sm),
        HabitChoices(
          children: [
            for (final course in courses)
              HabitChoice(
                label: course.name,
                isSelected: form.courses.contains(course.id),
                leading: HabitDot(Color(course.colorValue)),
                onTap: () => form.toggle(form.courses, course.id),
              ),
          ],
        ),
      ],
    );
  }
}
