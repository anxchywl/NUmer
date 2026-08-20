import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../create/habit_category_choices.dart';
import '../create/habit_form.dart';
import '../create/habit_form_sheet.dart';
import '../create/habit_name_step.dart';
import '../create/habit_schedule_step.dart';
import '../create/habit_sheet_frame.dart';
import '../data/habit_service.dart';
import '../models/habit_category.dart';
import '../widgets/habit_confirm.dart';

// creates a habit step by step and closes with it
class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, this.initialCategory});

  final HabitCategory? initialCategory;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends HabitFormSheetState<AddHabitSheet> {
  @override
  late final form = HabitForm(category: widget.initialCategory);

  @override
  String get mainTitle => AppLocalizations.of(context)!.habitCreateTitle;

  @override
  VoidCallback? get onMainBack => null;

  @override
  HabitStep get before => switch (step) {
    HabitStep.main ||
    HabitStep.category ||
    HabitStep.tracking => HabitStep.main,
    HabitStep.color => HabitStep.category,
    HabitStep.frequency => HabitStep.tracking,
    HabitStep.yearDate || HabitStep.schedule => HabitStep.frequency,
    HabitStep.start || HabitStep.end => HabitStep.schedule,
  };

  Future<void> _deleteCategory(HabitCategory category) async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<HabitService>();
    final answer = await showHabitConfirm<bool>(
      context,
      title: l10n.habitCategoryDeleteTitle,
      body: l10n.habitCategoryDeleteMessage(category.name),
      answers: [
        (label: l10n.delete, value: true, tone: HabitAnswerTone.danger),
      ],
    );
    final uid = mounted ? this.uid : null;
    if (answer != true || uid == null) return;
    await service.deleteCategory(uid, category.id);
    if (!mounted) return;
    form.change(() => form.category = habitCategoryChoices.first);
  }

  Future<void> _create() => whileSaving((uid) async {
    final navigator = Navigator.of(context);
    try {
      final habit = await context.read<HabitService>().createHabit(
        uid,
        form.create(),
      );
      if (mounted) closeHabitSheet(context, habit);
    } on HabitLimitReached {
      if (!mounted) return;
      // the sheet would cover the message
      closeHabitSheet(context);
      showAppMessage(
        navigator.context,
        AppLocalizations.of(navigator.context)!.habitLimit(maxHabits),
        isError: true,
      );
    }
  });

  @override
  Widget mainBody(BuildContext context) => step == HabitStep.schedule
      ? HabitScheduleStep(form: form, onStart: pickStart, onEnd: pickEnd)
      : HabitNameStep(
          form: form,
          focus: focus,
          custom: custom,
          onCreate: () => go(HabitStep.category),
          onDelete: _deleteCategory,
        );

  @override
  HabitSheetFooter ownFooter(AppLocalizations l10n) {
    VoidCallback? to(HabitStep next, {required bool isReady}) =>
        isReady ? () => go(next) : null;
    final isFirst = step == HabitStep.main;
    final isLast = step == HabitStep.schedule;
    return HabitSheetFooter(
      back: isFirst ? l10n.cancel : l10n.habitBack,
      onBack: isFirst ? () => Navigator.of(context).pop() : () => go(before),
      next: isLast ? l10n.habitCreateAction : l10n.habitNext,
      onNext: switch (step) {
        HabitStep.main => to(HabitStep.tracking, isReady: form.hasName),
        HabitStep.tracking => to(HabitStep.frequency, isReady: form.hasGoal),
        HabitStep.frequency => to(
          HabitStep.schedule,
          isReady: form.hasSchedule,
        ),
        _ => _create,
      },
      isBackArrow: !isFirst,
      isNextArrow: !isLast,
      isWide: isLast,
      isLoading: isSaving,
    );
  }
}
