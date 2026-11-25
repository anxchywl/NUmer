import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/drawn_line.dart';

const _barHeight = 20.0;
const _nameWidth = 36.0;

// how long each piece is, quiet and busy by turns
const _rows = [
  [3, 2, 5],
  [1, 4, 3, 2],
  [6, 2, 2],
  [2, 3, 5],
  [4, 1, 3, 2],
  [1, 5, 4],
];

// the day of a block without rooms and hours
Widget buildRoomsPreview(BuildContext context) => Padding(
  padding: const EdgeInsets.all(NumerSpace.md),
  child: Column(
    spacing: NumerSpace.md,
    children: [
      for (final row in _rows)
        Row(
          children: [
            const SizedBox(
              width: _nameWidth,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: DrawnLine(width: 24),
              ),
            ),
            for (final (index, length) in row.indexed)
              Expanded(
                flex: length,
                child: Container(
                  height: _barHeight,
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    borderRadius: BorderRadius.circular(NumerRadius.sm),
                  ),
                ),
              ),
          ],
        ),
    ],
  ),
);
