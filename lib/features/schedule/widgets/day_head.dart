import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'class_texts.dart';

const _circle = 36.0;

// a weekday over its date, the marked one in a circle
class DayHead extends StatelessWidget {
  const DayHead({
    super.key,
    required this.day,
    required this.isMarked,
    required this.isQuiet,
    required this.onTap,
  });

  final DateTime day;
  final bool isMarked;

  // without classes
  final bool isQuiet;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = NumerMotion.of(context, NumerMotion.base);
    final style = isQuiet && !isMarked
        ? context.text.item
        : context.text.itemStrong;
    return NumerPressable(
      onTap: onTap,
      selected: isMarked,
      semanticLabel: dayLong(context, day),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: NumerSpace.xs,
          children: [
            Text(
              weekdayShort(context, day.weekday),
              maxLines: 1,
              style: context.text.label,
            ),
            AnimatedContainer(
              duration: duration,
              width: _circle,
              height: _circle,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isMarked
                    ? scheme.primary
                    : scheme.primary.withValues(alpha: 0),
              ),
              child: Text(
                '${day.day}',
                style: style.copyWith(
                  color: isMarked
                      ? scheme.onPrimary
                      : isQuiet
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
