import 'package:flutter/painting.dart';

abstract final class NumerShadow {
  // only for a tile that is held above the page, 0 is resting and 1 is lifted
  static List<BoxShadow> lift(Color shadow, double t) => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.2 * t.clamp(0.0, 1.0)),
      offset: const Offset(0, 8),
      blurRadius: 24,
    ),
  ];

  // the edge of a card that lies on others like it
  static List<BoxShadow> card(Color shadow) => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.08),
      offset: const Offset(0, 1),
      blurRadius: 3,
    ),
  ];

  // a soft light around somebody who is studying, never under a surface
  static List<BoxShadow> halo(Color light) => [
    BoxShadow(
      color: light.withValues(alpha: 0.55),
      blurRadius: 14,
      spreadRadius: 5,
    ),
  ];
}
