import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../models/stats_models.dart';

class HabitStatsCard extends StatelessWidget {
  const HabitStatsCard({super.key, required this.habit, required this.stats});

  final Habit habit;
  final HabitStatsResult? stats;

  @override
  Widget build(BuildContext context) {
    final stats = this.stats;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              HabitIconDisc(habit: habit),
              const SizedBox(width: NumerSpace.md),
              Expanded(
                child: Text(
                  habit.name,
                  style: context.text.heading,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (stats == null)
            const NumerSkeleton(rows: 1)
          else
            _facts(context, stats),
        ],
      ),
    );
  }

  Widget _facts(BuildContext context, HabitStatsResult stats) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _fact(
          context,
          l10n.habitStatsCompletionRate,
          '${stats.completionRate.toStringAsFixed(1)}%',
        ),
        _fact(context, l10n.habitStatsCompleted, '${stats.completed}'),
        _fact(context, l10n.habitStatsMissed, '${stats.notCompleted}'),
      ],
    );
  }

  Widget _fact(BuildContext context, String label, String value) => Expanded(
    child: MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(right: NumerSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: context.text.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: context.text.figureSmall),
            ),
          ],
        ),
      ),
    ),
  );
}
