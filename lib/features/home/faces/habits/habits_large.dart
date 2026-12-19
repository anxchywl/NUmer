import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../home_face_frame.dart';
import '../parts/face_pill.dart';
import 'habit_ring.dart';
import 'habits_face_data.dart';
import 'habits_small.dart';
import 'habits_texts.dart';

class HabitsLarge extends StatelessWidget {
  const HabitsLarge({
    super.key,
    required this.data,
    required this.onOpen,
    required this.onToggle,
    required this.onAdd,
  });

  final HabitsFaceData data;
  final VoidCallback? onOpen;
  final ValueChanged<String>? onToggle;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context, l10n),
          const SizedBox(height: 18),
          if (data.total > 0)
            for (final item in data.shown) _row(context, l10n, item)
          else if (!data.hasHabits) ...[
            Expanded(
              child: Center(
                child: Text(
                  l10n.homeHabitsHint,
                  textAlign: TextAlign.center,
                  style: context.text.body,
                ),
              ),
            ),
            FacePill(label: l10n.habitsAddHabit, hasPlus: true, onTap: onAdd),
          ],
        ],
      ),
    );
  }

  Widget _header(BuildContext context, AppLocalizations l10n) {
    final text = context.text;
    return Row(
      children: [
        HomeFaceBounce(
          onTap: onOpen,
          child: HabitRing(
            size: 104,
            stroke: 10,
            progress: data.progress,
            child: HabitsCount(data: data, width: 76, hasTotalBelow: true),
          ),
        ),
        const SizedBox(width: NumerSpace.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.habitsNavLabel, style: text.label),
              const SizedBox(height: 2),
              Text(
                !data.hasHabits
                    ? l10n.homeHabitsNone
                    : data.total == 0
                    ? l10n.homeHabitsNothingDue
                    : l10n.homeHabitsToday(data.done, data.total),
                style: text.item,
              ),
              if (data.total > 0) ...[
                const SizedBox(height: 2),
                Text(
                  data.isAllDone
                      ? l10n.homeHabitsEveryDone
                      : l10n.homeHabitsLeft(data.total - data.done),
                  style: text.label.copyWith(fontWeight: FontWeight.w400),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, HabitFaceItem item) {
    final text = context.text;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final streak = streakText(l10n, item);
    final progress = item.isLimit || item.isPartial
        ? longProgress(l10n, item)
        : null;
    return NumerPressable(
      onTap: onToggle == null ? null : () => onToggle!(item.id),
      selected: item.isDone,
      semanticLabel: [item.name, ?progress, streak].join(', '),
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            _box(context, item),
            const SizedBox(width: NumerSpace.md),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: item.isDone
                        ? text.item.copyWith(color: muted)
                        : text.item,
                  ),
                  if (progress != null)
                    Text(
                      progress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.label,
                    ),
                ],
              ),
            ),
            const SizedBox(width: NumerSpace.sm),
            Text(streak, style: text.label),
          ],
        ),
      ),
    );
  }

  Widget _box(BuildContext context, HabitFaceItem item) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: item.isDone ? colors.primary : null,
        borderRadius: BorderRadius.circular(9),
        border: item.isDone
            ? null
            : Border.all(color: colors.outline, width: 2),
      ),
      child: item.isDone
          ? Icon(Icons.check_rounded, size: 18, color: colors.onPrimary)
          : item.type == HabitType.yesNo
          ? null
          : Icon(Icons.add_rounded, size: 16, color: colors.primary),
    );
  }
}
