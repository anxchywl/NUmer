import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

// the same as the header of the other tabs
const _height = 68.0;
const _editing = 56.0;
const _maxTextScale = 1.3;

// places in the header for one text size
class HomeHeaderLayout {
  HomeHeaderLayout._(this.statusBar, this.textScale, this.streak);

  factory HomeHeaderLayout.of(BuildContext context, {required double streak}) =>
      HomeHeaderLayout._(
        MediaQuery.paddingOf(context).top,
        MediaQuery.textScalerOf(
          context,
        ).clamp(minScaleFactor: 1, maxScaleFactor: _maxTextScale).scale(1),
        streak,
      );

  final double statusBar;

  // where the row starts, the same as on the other tabs
  double get top => NumerShellHeader.rowTop(statusBar);
  final double textScale;

  // how much of the streak is there, from 0 to 1
  final double streak;

  double get maxExtent => top + _height;

  // while home is edited, plus and done stay on screen
  double get editingExtent => top + _editing;

  double extentAt(double offset) =>
      (maxExtent - offset).clamp(editingExtent, maxExtent);

  @override
  bool operator ==(Object other) =>
      other is HomeHeaderLayout &&
      other.statusBar == statusBar &&
      other.textScale == textScale &&
      other.streak == streak;

  @override
  int get hashCode => Object.hash(statusBar, textScale, streak);
}

double mix(double from, double to, double t) => lerpDouble(from, to, t)!;

double homeTextWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
