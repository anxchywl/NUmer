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
}
