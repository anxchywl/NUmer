import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

const _days = 7;
const _firstHour = 9;
const _hours = 7;
const _hourWidth = 34.0;
const _cellHeight = 20.0;

// this week with every hour the same, so nothing looks booked
Widget buildClavisPreview(BuildContext context) {
  final now = DateTime.now();
  final weekday = DateFormat.E(Localizations.localeOf(context).languageCode);
  final days = [
    for (var i = 0; i < _days; i++)
      DateTime(now.year, now.month, now.day - now.weekday + 1 + i),
  ];
  return Padding(
    padding: const EdgeInsets.all(NumerSpace.md),
    child: Column(
      spacing: NumerSpace.xs,
      children: [
        Row(
          children: [
            const SizedBox(width: _hourWidth),
            for (final day in days)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      weekday.format(day),
                      maxLines: 1,
                      style: context.text.micro,
                    ),
                    Text('${day.day}', style: context.text.labelStrong),
                  ],
                ),
              ),
          ],
        ),
        for (var hour = 0; hour < _hours; hour++) _Hour(_firstHour + hour),
      ],
    ),
  );
}

class _Hour extends StatelessWidget {
  const _Hour(this.hour);

  final int hour;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: _hourWidth,
        child: Text(
          '${'$hour'.padLeft(2, '0')}:00',
          maxLines: 1,
          style: context.text.micro,
        ),
      ),
      for (var day = 0; day < _days; day++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(NumerRadius.sm),
              ),
              child: const SizedBox(height: _cellHeight),
            ),
          ),
        ),
    ],
  );
}
