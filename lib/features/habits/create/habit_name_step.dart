import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/habit_category.dart';
import '../widgets/habit_colors.dart';
import 'habit_category_choices.dart';
import 'habit_form.dart';
import 'habit_form_parts.dart';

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
        if (!isTyping) HabitLabel(l10n.habitExplainHabit),
        HabitField(
          key: const ValueKey('habit_name_input'),
          controller: form.name,
          focusNode: focus.nodeFor('name'),
          hint: l10n.habitNameLabel,
          formatters: habitNameFormatters,
        ),
        if (!isTyping) ..._categories(context, l10n),
      ],
    );
  }

  List<Widget> _categories(BuildContext context, AppLocalizations l10n) {
    final chosen = form.category;
    return [
      const SizedBox(height: NumerSpace.xl),
      HabitLabel(l10n.habitCategoryLabel),
      HabitChoices(
        children: [
          for (final category in [...custom, ...habitCategoryChoices])
            HabitChoice(
              label: habitCategoryName(l10n, category.name),
              isSelected: category.id == chosen?.id,
              leading: Icon(
                category.icon,
                size: 18,
                color: habitInk(Theme.of(context).colorScheme, category.color),
              ),
              onTap: () => form.change(() => form.category = category),
            ),
        ],
      ),
      const SizedBox(height: NumerSpace.sm),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          TextButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.habitCategoryCreateAction),
          ),
          if (chosen != null && chosen.isCustom)
            TextButton(
              onPressed: () => onDelete(chosen),
              child: Text(
                l10n.habitCategoryDeleteTitle,
                style: context.text.itemStrong.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    ];
  }
}
