import 'package:flutter/material.dart';

import 'numer_feedback.dart';

// draws nothing, it is how the buttons of material tell that they were pressed
class TapSplash extends InteractiveInkFeature {
  TapSplash({
    required super.controller,
    required super.referenceBox,
    required super.color,
    super.onRemoved,
  });

  static const InteractiveInkFeatureFactory factory = _TapSplashFactory();

  @override
  void paintFeature(Canvas canvas, Matrix4 transform) {}

  @override
  void confirm() {
    super.confirm();
    NumerFeedback.play(NumerTouch.tap);
  }
}

class _TapSplashFactory extends InteractiveInkFeatureFactory {
  const _TapSplashFactory();

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) => TapSplash(
    controller: controller,
    referenceBox: referenceBox,
    color: color,
    onRemoved: onRemoved,
  );
}
