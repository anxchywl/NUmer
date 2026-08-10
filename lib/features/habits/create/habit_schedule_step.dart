import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../widgets/habit_text.dart';
import 'habit_form.dart';
import 'habit_form_parts.dart';

class HabitScheduleStep extends StatelessWidget {
  const HabitScheduleStep({
    super.key,
    required this.form,
    required this.onStart,
    required this.onEnd,
  });

  final HabitForm form;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final end = form.endDate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HabitHint(l10n.habitChooseTimeRangeTitle),
        const SizedBox(height: NumerSpace.xs),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(NumerRadius.xl),
          ),
          child: Column(
            children: [
              _row(
                context,
                l10n.habitStartDateLabel,
                habitDate(l10n, form.startDate),
                onStart,
                const Icon(Icons.calendar_today_outlined, size: 20),
              ),
              Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
              Row(
                children: [
                  Expanded(
                    child: _row(
                      context,
                      l10n.habitEndDateLabel,
                      end == null ? l10n.habitNoEndDate : habitDate(l10n, end),
                      onEnd,
                      end == null ? const Icon(Icons.add_rounded) : null,
                    ),
                  ),
                  if (end != null)
                    NumerIconAction(
                      tooltip: l10n.habitRemoveEndDate,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => form.change(() => form.endDate = null),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    String title,
    String value,
    VoidCallback onTap,
    Widget? trailing,
  ) => NumerPressable(
    style: NumerPressStyle.tile,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.itemStrong),
                const SizedBox(height: 2),
                Text(value, style: context.text.item),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}
