import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'widgets/class_colors.dart';

const _gap = 4.0;
const _height = 214.0;

// for each day where its classes start, how long they are and their colour
const _days = [
  [(0.0, 0.2, 0), (0.34, 0.2, 1)],
  [(0.16, 0.32, 2), (0.62, 0.2, 3)],
  [(0.0, 0.2, 0), (0.34, 0.2, 1), (0.7, 0.2, 4)],
  [(0.16, 0.2, 2), (0.62, 0.2, 3)],
  [(0.34, 0.2, 1)],
];

// a week of classes without names and hours
Widget buildSchedulePreview(BuildContext context) => Padding(
  padding: const EdgeInsets.all(NumerSpace.md),
  child: SizedBox(
    height: _height,
    child: LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / _days.length;
        return Stack(
          children: [
            for (final (day, classes) in _days.indexed)
              for (final (from, length, color) in classes)
                Positioned(
                  left: day * width,
                  width: width - _gap,
                  top: from * _height,
                  height: length * _height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ClassColor(context, color).full,
                      borderRadius: BorderRadius.circular(NumerRadius.sm),
                    ),
                  ),
                ),
          ],
        );
      },
    ),
  ),
);
