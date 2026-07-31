import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/habit_facts.dart';
import '../data/habit_streaks.dart';
import '../models/habit.dart';

class HabitFactRow extends StatelessWidget {
  const HabitFactRow({
    super.key,
    required this.habit,
    required this.today,
    required this.mondayFirst,
  });

  final Habit habit;
  final DateTime today;
  final bool mondayFirst;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final streaks = habitStreaks(
      habit,
      habitDoneKeys(habit),
      today,
      mondayFirst: mondayFirst,
    );
    final kept = habitKept(habit, today, mondayFirst: mondayFirst);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fact(context, l10n.habitStreak, _length(l10n, streaks.current)),
        _fact(context, l10n.habitBest, _length(l10n, streaks.longest)),
        _fact(
          context,
          l10n.habitKept,
          kept == null
              ? l10n.habitKeptNew
              : NumberFormat.percentPattern(l10n.localeName).format(kept),
        ),
      ],
    );
  }

  String _length(AppLocalizations l10n, int count) {
    if (habit.frequencyType != HabitFrequencyType.repeatsInPeriod) {
      return l10n.homeHabitDays(count);
    }
    return switch (habit.frequencyPeriod) {
      HabitPeriod.month => l10n.homeHabitMonths(count),
      HabitPeriod.year => l10n.homeHabitYears(count),
      _ => l10n.homeHabitWeeks(count),
    };
  }

  Widget _fact(BuildContext context, String name, String value) => Expanded(
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: context.text.label),
          const SizedBox(height: 2),
          Text(value, style: context.text.heading),
        ],
      ),
    ),
  );
}
