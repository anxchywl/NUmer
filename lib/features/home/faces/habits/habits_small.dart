import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../home_face_frame.dart';
import 'habit_ring.dart';
import 'habits_face_data.dart';

class HabitsSmall extends StatelessWidget {
  const HabitsSmall({super.key, required this.data, required this.onOpen});

  final HabitsFaceData data;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isIdle = data.hasHabits && data.total == 0;
    return Stack(
      children: [
        Positioned(
          left: NumerSpace.lg,
          right: NumerSpace.lg,
          top: NumerSpace.lg,
          child: Text(
            l10n.habitsNavLabel,
            maxLines: 1,
            style: context.text.label,
          ),
        ),
        if (isIdle)
          Positioned(
            left: NumerSpace.lg,
            right: NumerSpace.lg,
            top: 40,
            height: 92,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.homeHabitsNothingDue,
                maxLines: 3,
                style: context.text.item,
              ),
            ),
          )
        else
          Positioned(
            left: 39,
            top: 40,
            child: HomeFaceBounce(
              onTap: onOpen,
              child: HabitRing(
                size: 92,
                stroke: 10,
                progress: data.progress,
                child: HabitsCount(data: data, width: 70),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: NumerSpace.lg,
          child: _strip(context),
        ),
      ],
    );
  }

  Widget _strip(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final (index, day) in data.week.indexed) ...[
        if (index > 0) const SizedBox(width: NumerSpace.sm),
        Container(
          width: 8,
          height: 8,
          decoration: _dot(
            Theme.of(context).colorScheme,
            day,
            isToday: index == data.week.length - 1,
          ),
        ),
      ],
    ],
  );

  BoxDecoration _dot(
    ColorScheme colors,
    HabitDay day, {
    required bool isToday,
  }) {
    final isFull = HabitsFaceData.isFull(day);
    return BoxDecoration(
      shape: BoxShape.circle,
      border: isToday ? Border.all(color: colors.primary, width: 2) : null,
      color: isFull
          ? colors.primary
          : isToday
          ? null
          : day.total == 0
          ? colors.outlineVariant
          : colors.primary.withValues(alpha: 0.18),
    );
  }
}

// how many are done, the way it sits in a ring
class HabitsCount extends StatelessWidget {
  const HabitsCount({
    super.key,
    required this.data,
    required this.width,
    this.hasTotalBelow = false,
  });

  final HabitsFaceData data;
  final double width;
  final bool hasTotalBelow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final total = l10n.homeOf('${data.total}');
    final below = data.total == 0
        ? l10n.homeHabitsWord
        : hasTotalBelow
        ? total
        : l10n.homeHabitsDone;
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('${data.done}', style: text.figure),
                if (data.total > 0 && !hasTotalBelow) ...[
                  const SizedBox(width: NumerSpace.xs),
                  Text(total, style: text.heading.copyWith(color: muted)),
                ],
              ],
            ),
          ),
          // the ring is narrower down there
          SizedBox(
            width: width * 0.82,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                below,
                style: text.label.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
