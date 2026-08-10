import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/habit.dart';
import '../widgets/habit_colors.dart';
import '../widgets/habit_ring.dart';
import '../widgets/habit_text.dart';

const _ringTarget = 56.0;
const _resting = 0.6;

// two lines of a name and one below it, larger text makes every row taller
double habitRowHeight(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  return max(80, scaler.scale(44) + scaler.scale(18) + 18);
}

// the look of one habit, without where it stands or how it is touched
class HabitRowView extends StatelessWidget {
  const HabitRowView({
    super.key,
    required this.habit,
    required this.amount,
    required this.share,
    required this.isDone,
    this.isDue = true,
    this.isFuture = false,
    this.isEditing = false,
    this.isSliding = false,
    this.onRing,
    this.onRestore,
  });

  final Habit habit;
  final double amount;
  final double share;
  final bool isDone;
  final bool isDue;
  final bool isFuture;
  final bool isEditing;
  final bool isSliding;
  final VoidCallback? onRing;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final faded = habit.archived || (isEditing && !isDue);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      child: Row(
        children: [
          Expanded(
            child: AnimatedOpacity(
              duration: NumerMotion.of(context, NumerMotion.base),
              opacity: faded
                  ? _resting
                  : isFuture
                  ? 0.5
                  : 1,
              child: Padding(
                padding: const EdgeInsets.only(left: NumerSpace.lg),
                child: Row(
                  children: [
                    HabitIconDisc(habit: habit),
                    const SizedBox(width: 14),
                    Expanded(child: _words(context)),
                  ],
                ),
              ),
            ),
          ),
          if (habit.archived) _restore(context) else _ring(context),
          const SizedBox(width: 6),
        ],
      ),
    );
  }

  Widget _words(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final said = habit.archived || !isDue
        ? habitRule(l10n, habit)
        : habitAmount(l10n, habit, amount);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          habit.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.heading,
        ),
        const SizedBox(height: 2),
        Text(
          said,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.label,
        ),
      ],
    );
  }

  Widget _restore(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerPressable(
      semanticLabel: l10n.habitRestoreNamed(habit.name),
      onTap: onRestore,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
        child: Text(
          l10n.habitRestore,
          style: context.text.itemStrong.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _ring(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final fast = NumerMotion.of(context, NumerMotion.base);
    final name = habit.name;
    final ring = SizedBox.square(
      dimension: _ringTarget,
      child: Center(
        child: HabitRing(
          color: habitInk(scheme, habit.color),
          share: share,
          isDone: isDone,
          isHeld: isSliding,
        ),
      ),
    );
    return AnimatedScale(
      duration: fast,
      scale: isEditing ? 0.8 : 1,
      child: AnimatedOpacity(
        duration: fast,
        opacity: !isDue
            ? 0
            : isEditing
            ? 0.3
            : isFuture
            ? 0.5
            : 1,
        child: isEditing || isFuture || !isDue
            ? ExcludeSemantics(child: ring)
            : NumerPressable(
                semanticLabel: habit.type != HabitType.yesNo
                    ? l10n.habitLogNamed(name)
                    : isDone
                    ? l10n.habitUnmarkNamed(name)
                    : l10n.habitMarkNamed(name),
                onTap: onRing,
                child: ring,
              ),
      ),
    );
  }
}

class HabitIconDisc extends StatelessWidget {
  const HabitIconDisc({super.key, required this.habit, this.size = 48});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: habitTint(scheme, habit.color),
        shape: BoxShape.circle,
      ),
      child: Icon(
        habitIcon(habit),
        size: size / 2,
        color: habitInk(scheme, habit.color),
      ),
    );
  }
}
