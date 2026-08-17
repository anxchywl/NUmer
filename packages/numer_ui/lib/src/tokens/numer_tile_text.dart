import 'package:flutter/material.dart';

import 'numer_text.dart';

// the type scale of tiles and the redesigned tabs
extension NumerTileText on NumerText {
  TextStyle _style(
    double size,
    double line,
    FontWeight weight, {
    Color? color,
    double tracking = 0,
  }) => body.copyWith(
    fontSize: size,
    height: line / size,
    fontWeight: weight,
    letterSpacing: tracking * size,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get micro => _style(11, 14, FontWeight.w600, color: meta.color);

  TextStyle get label => _style(13, 18, FontWeight.w500, color: meta.color);

  TextStyle get labelStrong => _style(13, 18, FontWeight.w600);

  TextStyle get item => _style(15, 20, FontWeight.w500);

  TextStyle get itemStrong => _style(15, 20, FontWeight.w600);

  TextStyle get heading => _style(17, 22, FontWeight.w600);

  // the words of the main button
  TextStyle get action => _style(16, 22, FontWeight.w600);

  TextStyle get figureSmall => _style(22, 28, FontWeight.w700, tracking: -0.01);

  TextStyle get pageTitle => _style(
    24,
    30,
    FontWeight.w700,
    tracking: -0.01,
    color: screenTitle.color,
  );

  TextStyle get figure => _style(28, 34, FontWeight.w700, tracking: -0.02);

  TextStyle get figureLarge => _style(44, 52, FontWeight.w700, tracking: -0.03);

  TextStyle get clock => _style(60, 68, FontWeight.w700, tracking: -0.03);

  TextStyle initials(double size) => _style(size, size * 1.25, FontWeight.w600);
}
