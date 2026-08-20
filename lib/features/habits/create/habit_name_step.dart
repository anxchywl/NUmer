import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/habit_category.dart';
import 'habit_category_chooser.dart';
import 'habit_form.dart';
import 'habit_form_parts.dart';
import 'habit_sheet_frame.dart';

class HabitNameStep extends StatelessWidget {
  const HabitNameStep({
    super.key,
    required this.form,
    required this.focus,
    required this.custom,
    required this.onCreate,
    required this.onDelete,
  });

  final HabitForm form;
  final NumerSheetFocusMode focus;
  final List<HabitCategory> custom;
  final VoidCallback onCreate;
  final ValueChanged<HabitCategory> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTyping = focus.hidesChrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isTyping) HabitSides(child: HabitLabel(l10n.habitExplainHabit)),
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
          const SizedBox(height: NumerSpace.xl),
          HabitSides(child: HabitLabel(l10n.habitCategoryLabel)),
          HabitCategoryChooser(
            form: form,
            custom: custom,
            onCreate: onCreate,
            onDelete: onDelete,
          ),
        ],
      ],
    );
  }
}
