import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/drawn_line.dart';

const _rows = 2;

// the grid of listings without pictures and prices
Widget buildMutoPreview(BuildContext context) => Padding(
  padding: const EdgeInsets.all(NumerSpace.md),
  child: Column(
    spacing: NumerSpace.md,
    children: [
      for (var row = 0; row < _rows; row++)
        Row(
          spacing: NumerSpace.sm,
          children: [
            Expanded(child: _Listing(isStrong: row == 0)),
            Expanded(child: _Listing(isStrong: row == 1)),
          ],
        ),
    ],
  ),
);

class _Listing extends StatelessWidget {
  const _Listing({required this.isStrong});

  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NumerSpace.xs,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isStrong
                  ? scheme.primaryContainer
                  : scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(NumerRadius.lg),
            ),
          ),
        ),
        const DrawnLine(width: 44),
        const DrawnLine(width: 64, isFaint: true),
      ],
    );
  }
}
