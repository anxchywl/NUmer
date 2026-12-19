import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../parts/face_pill.dart';
import 'habit_ring.dart';
import 'habits_face_data.dart';
import 'habits_texts.dart';

class HabitsMedium extends StatelessWidget {
  const HabitsMedium({
    super.key,
    required this.data,
    required this.onToggle,
    required this.onAdd,
  });

  final HabitsFaceData data;
  final ValueChanged<String>? onToggle;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    if (!data.hasHabits) return _empty(context);
    return Stack(
      children: [
        Positioned(
          left: NumerSpace.lg,
          right: NumerSpace.lg,
          top: 11,
          height: 44,
          child: _header(context),
        ),
        if (data.total == 0)
          Positioned(
            left: NumerSpace.lg,
            right: NumerSpace.lg,
            bottom: NumerSpace.lg,
            child: Text(
              AppLocalizations.of(context)!.homeHabitsNothingDue,
              style: context.text.item,
            ),
          )
        else
          Positioned(
            left: NumerSpace.md,
            right: NumerSpace.md,
            bottom: 14,
            height: 94,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, item) in data.shown.indexed) ...[
                  if (index > 0) const SizedBox(width: 2),
                  Expanded(child: _habit(context, item)),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final text = context.text;
    return Row(
      children: [
        Expanded(
          child: Text(
            data.isAllDone ? l10n.homeHabitsAllDone : l10n.habitsNavLabel,
            maxLines: 1,
            style: data.isAllDone
                ? text.label.copyWith(
                    color: Theme.of(context).extension<NumerColors>()?.success,
                  )
                : text.label,
          ),
        ),
        if (data.total > 0)
          Text.rich(
            TextSpan(
              text: '${data.done}',
              style: text.figure,
              children: [
                TextSpan(
                  text: ' ${l10n.homeOf('${data.total}')}',
                  style: text.heading.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _habit(BuildContext context, HabitFaceItem item) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final progress = item.isLimit || item.isPartial
        ? longProgress(l10n, item)
        : null;
    return NumerPressable(
      onTap: onToggle == null ? null : () => onToggle!(item.id),
      selected: item.isDone,
      semanticLabel: [item.name, ?progress].join(', '),
      child: SizedBox(
        height: 94,
        child: Column(
          children: [
            HabitRing(
              size: 52,
              stroke: 6,
              progress: item.progress,
              hasEnd: false,
              child: item.isDone
                  ? Icon(Icons.check_rounded, size: 20, color: colors.primary)
                  : item.isPartial
                  ? SizedBox(
                      width: 34,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          shortProgress(item),
                          style: context.text.labelStrong,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              item.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: context.text.label.copyWith(
                height: 16 / 13,
                color: item.isDone ? null : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.habitsNavLabel, style: context.text.label),
          Text(
            l10n.homeHabitsPitch,
            maxLines: 2,
            style: context.text.label.copyWith(fontWeight: FontWeight.w400),
          ),
          const Spacer(),
          FacePill(label: l10n.habitsAddHabit, hasPlus: true, onTap: onAdd),
        ],
      ),
    );
  }
}
