import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/drawn_line.dart';

const _days = 7;
const _rows = 3;

// the days and a few events without words, nothing here pretends to be real
Widget buildEventsPreview(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  final today = DateTime.now();
  final weekday = DateFormat.E(Localizations.localeOf(context).languageCode);
  return Padding(
    padding: const EdgeInsets.all(NumerSpace.md),
    child: Column(
      spacing: NumerSpace.md,
      children: [
        Row(
          children: [
            for (var i = 0; i < _days; i++)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      weekday.format(
                        DateTime(today.year, today.month, today.day + i),
                      ),
                      maxLines: 1,
                      style: context.text.micro,
                    ),
                    Text(
                      '${DateTime(today.year, today.month, today.day + i).day}',
                      style: context.text.itemStrong,
                    ),
                  ],
                ),
              ),
          ],
        ),
        for (var i = 0; i < _rows; i++)
          Row(
            spacing: NumerSpace.sm,
            children: [
              const DrawnLine(width: 28),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NumerSpace.xs,
                  children: [
                    DrawnLine(width: i.isEven ? 104 : 84),
                    const DrawnLine(width: 60, isFaint: true),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(NumerRadius.md),
                ),
                child: const SizedBox.square(dimension: 40),
              ),
            ],
          ),
      ],
    ),
  );
}
