import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../widgets/habit_colors.dart';

const _circle = 40.0;
const _joined = 0.22;

// one day of the month, joined with the done days beside it
class HabitDayCell extends StatelessWidget {
  const HabitDayCell({
    super.key,
    required this.day,
    required this.color,
    required this.isDone,
    required this.isStarted,
    required this.joinsBefore,
    required this.joinsAfter,
    required this.isToday,
    required this.label,
    required this.onTap,
  });

  final int day;
  final Color color;
  final bool isDone;

  // something is logged, less than the goal
  final bool isStarted;
  final bool joinsBefore;
  final bool joinsAfter;
  final bool isToday;
  final String label;

  // null on a day that cannot be marked
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = habitInk(scheme, color);
    final duration = NumerMotion.of(context, NumerMotion.fast);
    final number = isDone
        ? habitDigit(scheme, ink)
        : scheme.onSurface.withValues(alpha: onTap == null ? 0.38 : 1);
    return NumerPressable(
      semanticLabel: label,
      selected: isDone,
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (joinsBefore || joinsAfter)
            Row(
              children: [
                Expanded(child: _band(ink, joinsBefore)),
                Expanded(child: _band(ink, joinsAfter)),
              ],
            ),
          AnimatedContainer(
            duration: duration,
            width: _circle,
            height: _circle,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone
                  ? ink
                  : isStarted
                  ? habitTint(scheme, color)
                  : ink.withValues(alpha: 0),
            ),
          ),
          FittedBox(
            child: AnimatedDefaultTextStyle(
              duration: duration,
              style:
                  (isDone || isToday
                          ? context.text.itemStrong
                          : context.text.item)
                      .copyWith(color: number),
              child: Text('$day'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _band(Color ink, bool isJoined) => Container(
    height: _circle,
    color: isJoined ? ink.withValues(alpha: _joined) : null,
  );
}
