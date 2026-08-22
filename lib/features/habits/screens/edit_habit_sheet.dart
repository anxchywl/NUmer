import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/value_row.dart';

import '../create/habit_category_chooser.dart';
import '../create/habit_course_choices.dart';
import '../create/habit_form.dart';
import '../create/habit_form_parts.dart';
import '../create/habit_form_sheet.dart';
import '../create/habit_schedule_step.dart';
import '../create/habit_sheet_frame.dart';
import '../create/habit_tracking_step.dart';
import '../data/habit_service.dart';
import '../habit_editing.dart';
import '../models/habit.dart';
import '../widgets/habit_text.dart';

// changes a habit from today on, the days before keep what they were asked
class EditHabitSheet extends StatefulWidget {
  const EditHabitSheet({super.key, required this.habit, this.onBack});

  final Habit habit;

  // back to what the sheet showed before, without it the sheet closes
  final VoidCallback? onBack;

  @override
  State<EditHabitSheet> createState() => _EditHabitSheetState();
}

class _EditHabitSheetState extends HabitFormSheetState<EditHabitSheet> {
  @override
  late final form = HabitForm.of(widget.habit);

  @override
  String get mainTitle => AppLocalizations.of(context)!.habitEditTitle;

  @override
  VoidCallback? get onMainBack => widget.onBack;

  @override
  HabitStep get before => switch (step) {
    HabitStep.color => HabitStep.category,
    HabitStep.yearDate => HabitStep.frequency,
    _ => HabitStep.main,
  };

  bool get _canSave =>
      form.hasName && form.hasGoal && form.hasSchedule && form.isChanged;

  Future<void> _save() => whileSaving((uid) async {
    await context.read<HabitService>().editHabit(
      uid,
      before: form.old!,
      after: form.edited(),
    );
    if (mounted) (widget.onBack ?? () => closeHabitSheet(context))();
  });

  // the sheet leaves with the habit
  Future<void> _delete() async {
    final editing = HabitEditing.of(context);
    final wasDeleted = await editing?.askToRemove(widget.habit);
    if (wasDeleted == true && mounted) closeHabitSheet(context);
  }

  // a changed step can be saved right there, the bin stays on the first one
  @override
  HabitSheetFooter ownFooter(AppLocalizations l10n) {
    final isMain = step == HabitStep.main;
    final closes = isMain && widget.onBack == null;
    return HabitSheetFooter(
      back: closes ? l10n.cancel : l10n.habitBack,
      isBackArrow: !closes,
      onBack: closes
          ? () => Navigator.of(context).pop()
          : isMain
          ? widget.onBack!
          : () => go(before),
      next: l10n.save,
      onNext: _canSave ? _save : null,
      isWide: true,
      isLoading: isSaving,
      onDelete: isMain ? _delete : null,
    );
  }

  @override
  Widget mainBody(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTyping = focus.hidesChrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!focus.hides('name'))
          HabitSides(
            key: const ValueKey('name'),
            child: HabitField(
              key: const ValueKey('habit_name_input'),
              controller: form.name,
              focusNode: focus.nodeFor('name'),
              hint: l10n.habitNameLabel,
              formatters: habitNameFormatters,
            ),
          ),
        if (!isTyping) ...[
          const SizedBox(height: NumerSpace.md),
          HabitCategoryChooser(
            form: form,
            custom: custom,
            onCreate: () => go(HabitStep.category),
          ),
        ],
        if (!focus.hides('target') || !focus.hides('unit'))
          HabitSides(
            key: const ValueKey('goal'),
            child: Padding(
              padding: EdgeInsets.only(top: isTyping ? 0 : NumerSpace.sm),
              child: HabitGoalFields(form: form, focus: focus),
            ),
          ),
        if (!isTyping) HabitSides(child: _rest(context, l10n)),
      ],
    );
  }

  Widget _rest(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      HabitCourseChoices(
        form: form,
        courses: context.watch<AppState>().courses,
      ),
      const SizedBox(height: NumerSpace.sm),
      ValueRow(
        title: l10n.habitTrackingTitle,
        value: habitTypeName(l10n, form.type),
        onTap: () => go(HabitStep.tracking),
      ),
      ValueRow(
        title: l10n.habitFrequencySectionTitle,
        value: habitRule(l10n, form.edited()),
        isMissing: !form.hasSchedule,
        onTap: () => go(HabitStep.frequency),
      ),
      HabitScheduleStep(form: form, onStart: pickStart, onEnd: pickEnd),
      if (form.isFromTomorrow)
        HabitHint(l10n.habitFromTomorrow, textAlign: TextAlign.center),
    ],
  );
}
