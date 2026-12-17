import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/drawn_line.dart';

import 'widgets/class_colors.dart';

const _rows = [48.0, 72.0, 56.0, 64.0, 44.0];

// a day of classes without names and hours
Widget buildSchedulePreview(BuildContext context) => Padding(
  padding: const EdgeInsets.all(NumerSpace.md),
  child: Column(
    spacing: NumerSpace.lg,
    children: [
      for (final (index, width) in _rows.indexed)
        Row(
          spacing: NumerSpace.sm,
          children: [
            const DrawnLine(width: 22),
            Container(
              width: 4,
              height: 30,
              decoration: BoxDecoration(
                color: ClassColor(context, index).full,
                borderRadius: BorderRadius.circular(NumerRadius.full),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NumerSpace.sm,
              children: [
                DrawnLine(width: width),
                DrawnLine(width: width * 0.6),
              ],
            ),
          ],
        ),
    ],
  ),
);
