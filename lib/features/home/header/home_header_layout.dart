import 'dart:math';
import 'dart:ui';

import 'package:flutter/widgets.dart';

const _hero = 88.0;
const _bar = 56.0;
const _maxTextScale = 1.3;
const _dotPitch = 20.0;
const _minDotPitch = 12.0;

// places in the header for one text size, all below the status bar
class HomeHeaderLayout {
  HomeHeaderLayout._(this.statusBar, this.textScale);

  factory HomeHeaderLayout.of(BuildContext context) => HomeHeaderLayout._(
    MediaQuery.paddingOf(context).top,
    MediaQuery.textScalerOf(
      context,
    ).clamp(minScaleFactor: 1, maxScaleFactor: _maxTextScale).scale(1),
  );

  final double statusBar;
  final double textScale;

  double get maxExtent => statusBar + _hero * textScale;
  double get minExtent => statusBar + _bar;
  double get barCentre => statusBar + _bar / 2;

  double extentAt(double offset) =>
      (maxExtent - offset).clamp(minExtent, maxExtent);

  double y(double value) => statusBar + value * textScale;

  @override
  bool operator ==(Object other) =>
      other is HomeHeaderLayout &&
      other.statusBar == statusBar &&
      other.textScale == textScale;

  @override
  int get hashCode => Object.hash(statusBar, textScale);
}

// parts leave one after another while the header shrinks from 0 to 1
double homeHeaderFade(double progress, double speed) =>
    (1 - progress * speed).clamp(0.0, 1.0);

double mix(double from, double to, double t) => lerpDouble(from, to, t)!;

// null when the days would touch the text, then they stay out
double? homeDotPitch(double free, int days) {
  final pitch = min(_dotPitch, free / days);
  return pitch < _minDotPitch ? null : pitch;
}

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
