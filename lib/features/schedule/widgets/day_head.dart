import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'class_texts.dart';

const _circle = 36.0;

// a weekday over its date, today in a circle
class DayHead extends StatelessWidget {
  const DayHead({
    super.key,
    required this.day,
    required this.isMarked,
    required this.isQuiet,
    required this.hasDate,
  });

  final DateTime day;
  final bool isMarked;

  // without classes
  final bool isQuiet;
  final bool hasDate;

  @override
  Widget build(BuildContext context) {
    final duration = NumerMotion.of(context, NumerMotion.slow);
    return Semantics(
      label: hasDate
          ? dayLong(context, day)
          : weekdayLong(context, day.weekday),
      selected: hasDate && isMarked,
      excludeSemantics: true,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              weekdayShort(context, day.weekday),
              maxLines: 1,
              style: context.text.label,
            ),
            ClipRect(
              child: AnimatedAlign(
                duration: duration,
                curve: NumerMotion.enter,
                alignment: Alignment.topCenter,
                heightFactor: hasDate ? 1 : 0,
                child: AnimatedOpacity(
                  duration: duration,
                  opacity: hasDate ? 1 : 0,
                  child: _date(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _date(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = isQuiet && !isMarked
        ? context.text.item
        : context.text.itemStrong;
    return Container(
      width: _circle,
      height: _circle,
      margin: const EdgeInsets.only(top: NumerSpace.xs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isMarked ? scheme.primary : null,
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
    );
  }
}
