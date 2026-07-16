import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

typedef FigurePart = ({String text, bool isUnit});

// the localized duration cut into numbers and their units
List<FigurePart> durationParts(AppLocalizations l10n, int seconds) => [
  // the sign of under a minute stays with its number
  for (final word in formatDuration(
    l10n,
    seconds,
  ).replaceFirst('< ', '<\u00a0').split(' '))
    (text: word, isUnit: !word.contains(RegExp(r'\d'))),
];

// hours with bare minutes, the way a ring has room for: 1 h 05
List<FigurePart> compactDurationParts(AppLocalizations l10n, int seconds) {
  final parts = durationParts(l10n, seconds);
  if (parts.length < 4) return parts;
  return [
    ...parts.take(2),
    (text: parts[2].text.padLeft(2, '0'), isUnit: false),
  ];
}

class FigureText extends StatelessWidget {
  const FigureText({
    super.key,
    required this.parts,
    required this.numberStyle,
    required this.unitStyle,
    this.unitGap = 3,
    this.partGap = 6,
    this.alignment = Alignment.centerLeft,
  });

  final List<FigurePart> parts;
  final TextStyle numberStyle;
  final TextStyle unitStyle;
  final double unitGap;
  final double partGap;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          for (final (index, part) in parts.indexed) ...[
            if (index > 0) SizedBox(width: part.isUnit ? unitGap : partGap),
            Text(
              part.text,
              maxLines: 1,
              style: part.isUnit
                  ? unitStyle.copyWith(color: muted)
                  : numberStyle,
            ),
          ],
        ],
      ),
    );
  }
}
