import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/swipe_row.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/word_choice.dart';

import '../models/habit_category.dart';
import '../widgets/habit_colors.dart';
import 'habit_category_choices.dart';
import 'habit_form.dart';
import 'habit_sheet_frame.dart';

// all categories in one row, the chosen one underlined, a plus after the last
class HabitCategoryChooser extends StatelessWidget {
  const HabitCategoryChooser({
    super.key,
    required this.form,
    required this.custom,
    required this.onCreate,
    this.onDelete,
  });

  final HabitForm form;
  final List<HabitCategory> custom;
  final VoidCallback onCreate;

  // offered under a chosen category of one's own, never without it
  final ValueChanged<HabitCategory>? onDelete;

  // the category of an edited habit may be gone from this device
  List<HabitCategory> get _all {
    final known = [...custom, ...habitCategoryChoices];
    final old = form.old;
    if (old == null || known.any((each) => each.name == old.category)) {
      return known;
    }
    return [
      HabitCategory(
        id: old.category,
        name: old.category,
        color: old.color,
        iconCodePoint: old.iconCodePoint,
      ),
      ...known,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final all = _all;
    final name = form.category?.name ?? form.old?.category;
    final chosen = all.where((each) => each.name == name).firstOrNull;
    final onDelete = this.onDelete;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwipeRow(
          side: habitSheetSide,
          selected: all.indexWhere((each) => each.name == name),
          spacing: NumerSpace.sm,
          children: [
            for (final category in all)
              WordChoice(
                label: habitCategoryName(l10n, category.name),
                isSelected: category.name == name,
                color: habitInk(scheme, category.color),
                leading: Icon(
                  category.icon,
                  size: 18,
                  color: habitInk(scheme, category.color),
                ),
                onTap: () => _choose(category),
              ),
            NumerIconAction(
              tooltip: l10n.habitCategoryCreateAction,
              onPressed: onCreate,
              icon: Icon(Icons.add_rounded, color: scheme.primary),
            ),
          ],
        ),
        if (chosen != null && chosen.isCustom && onDelete != null)
          Center(
            child: TextButton(
              onPressed: () => onDelete(chosen),
              child: Text(
                l10n.habitCategoryDeleteTitle,
                style: context.text.itemStrong.copyWith(color: scheme.error),
              ),
            ),
          ),
      ],
    );
  }

  // back on its own category, a habit has its own colour and icon again
  void _choose(HabitCategory category) => form.change(
    () => form.category = category.name == form.old?.category ? null : category,
  );
}
