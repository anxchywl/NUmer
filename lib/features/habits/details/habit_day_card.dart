import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../create/habit_form_parts.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import '../widgets/habit_colors.dart';
import '../widgets/habit_ring.dart';
import '../widgets/habit_text.dart';

const _ring = 136.0;
const habitTimeStep = 300.0;

// one day of a habit, large enough to change with a thumb
class HabitDayCard extends StatelessWidget {
  const HabitDayCard({
    super.key,
    required this.habit,
    required this.amount,
    required this.dayName,
    required this.canLog,
    required this.isScheduled,
    required this.onAmount,
    required this.onRing,
  });

  final Habit habit;
  final double amount;
  final String dayName;
  final bool canLog;
  final bool isScheduled;
  final ValueChanged<double> onAmount;
  final VoidCallback onRing;

  double get _step => habit.type == HabitType.time ? habitTimeStep : 1;

  // a limit or an exact goal ends where it is met, unless studying passed it
  double get _most => switch (habit.comparator) {
    HabitComparator.lessThan ||
    HabitComparator.exactly => max(habit.targetValue, amount),
    _ => habit.type == HabitType.time ? 86399 : 10000,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasSteps = canLog && habit.type != HabitType.yesNo;
    final step = habit.type == HabitType.time
        ? habitDuration(l10n, _step)
        : '1 ${habit.unit ?? ''}'.trim();
    return Container(
      constraints: const BoxConstraints(minHeight: 176),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (hasSteps) ...[
            _button(
              context,
              Icons.remove_rounded,
              l10n.habitLessNamed(step),
              amount > 0 ? amount - _step : null,
            ),
            const Flexible(child: SizedBox(width: NumerSpace.xl)),
          ],
          _dial(context, l10n),
          if (hasSteps) ...[
            const Flexible(child: SizedBox(width: NumerSpace.xl)),
            _button(
              context,
              Icons.add_rounded,
              l10n.habitMoreNamed(step),
              amount < _most ? amount + _step : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _button(
    BuildContext context,
    IconData icon,
    String label,
    double? next,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return HabitHoldButton(
      label: label,
      onStep: next == null
          ? null
          : () => onAmount(next.clamp(0, _most).toDouble()),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: scheme.onSurface.withValues(alpha: next == null ? 0.38 : 1),
        ),
      ),
    );
  }

  Widget _dial(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final ink = habitInk(scheme, habit.color);
    final (value, below) = _words(l10n);
    final dial = SizedBox.square(
      dimension: _ring,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(6),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 12,
                  strokeAlign: BorderSide.strokeAlignCenter,
                  color: habitTint(scheme, habit.color),
                ),
              ),
            ),
          ),
          HabitRing(
            color: ink,
            share: habit.isMet(amount) ? 1 : habit.shareOf(amount),
            isDone: false,
            size: _ring,
            stroke: 12,
            hasTrack: false,
          ),
          Padding(
            padding: const EdgeInsets.all(NumerSpace.xl),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(value, style: context.text.figure),
                  Text(below, style: context.text.label),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (!canLog) return MergeSemantics(child: dial);
    final name = habit.name;
    return NumerPressable(
      semanticLabel:
          '$value $below, ${habit.type != HabitType.yesNo
              ? l10n.habitLogNamed(name)
              : habit.isMet(amount)
              ? l10n.habitUnmarkNamed(name)
              : l10n.habitMarkNamed(name)}',
      onTap: onRing,
      child: dial,
    );
  }

  (String, String) _words(AppLocalizations l10n) {
    if (habit.type == HabitType.yesNo) {
      final state = amount > 0
          ? l10n.habitStateDone
          : isScheduled
          ? l10n.habitStateTodo
          : l10n.habitStateRest;
      return (state, dayName);
    }
    final target = l10n.habitOfTarget(habitTarget(l10n, habit));
    return habit.type == HabitType.time
        ? (habitDuration(l10n, amount), target)
        : (habitNumber(l10n, amount), target);
  }
}
