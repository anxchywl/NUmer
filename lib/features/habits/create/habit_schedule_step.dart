import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../widgets/habit_text.dart';
import 'habit_form.dart';
import 'habit_sheet_frame.dart';

const _crossSize = 20.0;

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
    final end = form.endDate;
    return Column(
      children: [
        _row(
          context,
          l10n.habitStartDateLabel,
          habitDate(l10n, form.startDate),
          onStart,
        ),
        Row(
          children: [
            Expanded(
              child: _row(
                context,
                l10n.habitEndDateLabel,
                end == null ? l10n.habitNoEndDate : habitDate(l10n, end),
                onEnd,
              ),
            ),
            if (end != null)
              HabitEdgeIcon(
                isEnd: true,
                inset: (48 - _crossSize) / 2,
                child: NumerIconAction(
                  tooltip: l10n.habitRemoveEndDate,
                  icon: const Icon(Icons.close_rounded, size: _crossSize),
                  onPressed: () => form.change(() => form.endDate = null),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // the value is in the accent, it is what a tap changes
  Widget _row(
    BuildContext context,
    String title,
    String value,
    VoidCallback onTap,
  ) => NumerPressable(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Row(
        spacing: NumerSpace.md,
        children: [
          Expanded(child: Text(title, style: context.text.item)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.text.itemStrong.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
