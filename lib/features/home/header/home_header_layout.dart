import 'dart:ui';

import 'package:flutter/widgets.dart';

const _hero = 88.0;
const _bar = 56.0;
const _dateCentre = 13.0;
const _blockCentre = 38.0;
const _maxTextScale = 1.3;

// places in the header for one text size, all below the status bar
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
  final double textScale;

  // how much of the streak is there, from 0 to 1
  final double streak;

  double get maxExtent => statusBar + mix(_bar, _hero, streak) * textScale;

  // while home is edited, plus and done stay on screen
  double get editingExtent => statusBar + _bar;
  double get barCentre => statusBar + _bar / 2;

  // the middle of the date, or of the date with the streak under it
  double get restCentre => y(mix(_dateCentre, _blockCentre, streak));

  double extentAt(double offset) =>
      (maxExtent - offset).clamp(editingExtent, maxExtent);

  double y(double value) => statusBar + value * textScale;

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
