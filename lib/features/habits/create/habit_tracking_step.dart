import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';

import '../models/habit.dart';
import 'habit_form.dart';
import 'habit_form_parts.dart';
import 'habit_time_boxes.dart';
import 'habit_type_row.dart';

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
    final isTyping = focus.hidesChrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final type in HabitType.values) ...[
          if (!isTyping) ...[
            if (type != HabitType.values.first)
              const SizedBox(height: NumerSpace.sm),
            _type(context, type),
          ],
          // keyed, what folds away around a field may not rebuild it
          if (type == form.type && type != HabitType.yesNo)
            Padding(
              key: const ValueKey('goal'),
              padding: EdgeInsets.only(top: isTyping ? 0 : NumerSpace.sm),
              child: HabitGoalFields(form: form, focus: focus, isSimple: true),
            ),
        ],
        if (!isTyping) ..._more(context),
      ],
    );
  }

  Widget _type(BuildContext context, HabitType type) {
    final l10n = AppLocalizations.of(context)!;
    return HabitTypeRow(
      icon: switch (type) {
        HabitType.yesNo => Icons.check_rounded,
        HabitType.numeric => Icons.tag_rounded,
        HabitType.time => Icons.schedule_rounded,
      },
      title: habitTypeName(l10n, type),
      hint: switch (type) {
        HabitType.yesNo => l10n.habitTrackingYesNoDescription,
        HabitType.numeric => l10n.habitTrackingNumericDescription,
        HabitType.time => l10n.habitTrackingTimeDescription,
      },
      isSelected: type == form.type,
      onTap: () => form.change(() => form.type = type),
    );
  }

  // most habits need none of it, so it waits behind one word
  List<Widget> _more(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasGoal = form.type != HabitType.yesNo;
    final hasCourses = courses.isNotEmpty && form.type != HabitType.numeric;
    if (!hasGoal && !hasCourses) return const [];
    if (!form.showsMore) {
      return [
        const SizedBox(height: NumerSpace.sm),
        Center(
          child: TextButton(
            onPressed: () => form.change(() => form.showsMore = true),
            child: Text(l10n.habitMoreOptions),
          ),
        ),
      ];
    }
    return [
      const SizedBox(height: NumerSpace.lg),
      if (hasGoal) HabitComparators(form: form),
      HabitCourseChoices(form: form, courses: courses),
    ];
  }
}

// how much a day asks for, a habit that is only done or not has none
class HabitGoalFields extends StatelessWidget {
  const HabitGoalFields({
    super.key,
    required this.form,
    required this.focus,
    this.isSimple = false,
  });

  final HabitForm form;
  final NumerSheetFocusMode focus;

  // only the goal itself
  final bool isSimple;

  @override
  Widget build(BuildContext context) {
    if (form.type == HabitType.yesNo) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!focus.hidesChrome && !isSimple) ...[
          HabitComparators(form: form),
          const SizedBox(height: NumerSpace.sm),
        ],
        if (form.type == HabitType.numeric)
          _numbers(l10n)
        else if (!focus.hidesChrome)
          HabitTimeBoxes(
            seconds: form.seconds,
            hasSeconds: form.hasSeconds,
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

const _comparators = [
  HabitComparator.atLeast,
  HabitComparator.lessThan,
  HabitComparator.exactly,
];

class HabitComparators extends StatelessWidget {
  const HabitComparators({super.key, required this.form});

  final HabitForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ModeSwitch(
      labels: [
        l10n.habitComparatorAtLeast,
        l10n.habitComparatorLessThan,
        l10n.habitComparatorExactly,
      ],
      selected: _comparators.indexOf(form.comparator),
      onSelect: (index) {
        HapticFeedback.selectionClick();
        form.change(() => form.comparator = _comparators[index]);
      },
    );
  }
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
                color: Color(course.colorValue),
                onTap: () => form.toggle(form.courses, course.id),
              ),
          ],
        ),
      ],
    );
  }
}
