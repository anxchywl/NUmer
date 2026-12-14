import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

class HabitsEmptySliver extends StatelessWidget {
  const HabitsEmptySliver.noHabits({super.key, required this.onCreate})
    : dueDate = null;

  const HabitsEmptySliver.nothingDue({
    super.key,
    required DateTime this.dueDate,
    required this.onCreate,
  });

  final DateTime? dueDate;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = dueDate;
    return SliverToBoxAdapter(
      child: NumerEmptyState(
        message: date == null
            ? l10n.habitsEmptyListTitle
            : DateUtils.isSameDay(date, DateTime.now())
            ? l10n.habitsEmptyToday
            : l10n.habitsEmptyDay,
        actionLabel: l10n.habitsAddHabit,
        onAction: onCreate,
        primaryAction: date == null,
      ),
    );
  }
}
