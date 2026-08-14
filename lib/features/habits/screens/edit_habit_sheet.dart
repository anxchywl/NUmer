import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../create/habit_category_choices.dart';
import '../create/habit_form.dart';
import '../create/habit_form_parts.dart';
import '../create/habit_sheet_frame.dart';
import '../create/habit_tracking_step.dart';
import '../data/habit_service.dart';
import '../habit_editing.dart';
import '../models/habit.dart';
import '../widgets/habit_text.dart';

// changes what may change, the type and the schedule stay as they were made
class EditHabitSheet extends StatefulWidget {
  const EditHabitSheet({super.key, required this.habit, this.onBack});

  final Habit habit;

  // back to what the sheet showed before, without it the sheet closes
  final VoidCallback? onBack;

  @override
  State<EditHabitSheet> createState() => _EditHabitSheetState();
}

class _EditHabitSheetState extends State<EditHabitSheet> {
  final _focus = NumerSheetFocusMode();
  late final _form = HabitForm.of(widget.habit);
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _form.addListener(_rebuild);
  }

  @override
  void dispose() {
    _form.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  Future<void> _save() async {
    final uid = context.read<AuthController>().currentUser?.uid;
    if (uid == null || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await context.read<HabitService>().createHabit(uid, _form.edited());
      if (mounted) (widget.onBack ?? () => closeHabitSheet(context))();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // the message with undo belongs to the page below
  Future<void> _reset() async {
    final wasReset = await HabitEditing.of(context)?.askToReset(widget.habit);
    if (wasReset == true && mounted) closeHabitSheet(context);
  }

  // asked and undone on the page below, the sheet leaves with the habit
  Future<void> _delete() async {
    final page = Navigator.of(context).context;
    final wasDeleted = await HabitEditing.of(page)?.askToRemove(widget.habit);
    if (wasDeleted == true && mounted) closeHabitSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSave = _form.hasName && _form.hasGoal && _form.isChanged;
    return HabitSheetFrame(
      focus: _focus,
      title: l10n.habitEditTitle,
      body: _body,
      footer: HabitSheetFooter(
        back: widget.onBack == null ? l10n.cancel : l10n.habitBack,
        isBackArrow: widget.onBack != null,
        onBack: widget.onBack ?? () => Navigator.of(context).pop(),
        next: l10n.save,
        onNext: canSave ? _save : null,
        isWide: true,
        isLoading: _isSaving,
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTyping = _focus.hidesChrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_focus.hides('name')) ...[
          if (!isTyping) HabitLabel(l10n.habitNameLabel),
          HabitField(
            key: const ValueKey('habit_name_input'),
            controller: _form.name,
            focusNode: _focus.nodeFor('name'),
            hint: l10n.habitNameLabel,
            formatters: habitNameFormatters,
          ),
        ],
        if (!_focus.hides('target') || !_focus.hides('unit'))
          Padding(
            key: const ValueKey('goal'),
            padding: EdgeInsets.only(top: isTyping ? 0 : NumerSpace.md),
            child: HabitGoalFields(form: _form, focus: _focus),
          ),
        if (!isTyping) ...[
          HabitCourseChoices(
            form: _form,
            courses: context.watch<AppState>().courses,
          ),
          const SizedBox(height: NumerSpace.md),
          ..._fixed(context, l10n),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _reset,
                child: Text(l10n.habitResetProgressTitle),
              ),
              TextButton(
                onPressed: _delete,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: Text(l10n.delete),
              ),
            ],
          ),
        ],
      ],
    );
  }

  // chosen once, when the habit was made
  List<Widget> _fixed(BuildContext context, AppLocalizations l10n) {
    final habit = widget.habit;
    final end = habit.endDate;
    return [
      for (final (label, value) in [
        (l10n.habitCategoryLabel, habitCategoryName(l10n, habit.category)),
        (l10n.habitTrackingTitle, habitTypeName(l10n, habit.type)),
        (l10n.habitFrequencySectionTitle, habitRule(l10n, habit)),
        (l10n.habitStartDateLabel, habitDate(l10n, habit.startDate)),
        (
          l10n.habitEndDateLabel,
          end == null ? l10n.habitNoEndDate : habitDate(l10n, end),
        ),
      ])
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: MergeSemantics(
            child: Row(
              children: [
                Expanded(child: Text(label, style: context.text.item)),
                const SizedBox(width: NumerSpace.md),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: context.text.item.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: NumerSpace.sm),
    ];
  }
}
