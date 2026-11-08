import 'package:flutter/material.dart';

import 'numer_feedback.dart';

// draws nothing, it is how the buttons of material tell that they were pressed
class TapSplash extends InteractiveInkFeature {
  TapSplash({
    required super.controller,
    required super.referenceBox,
    required super.color,
    required this.touch,
    super.onRemoved,
  });

  static const InteractiveInkFeatureFactory factory = TapSplashFactory(
    NumerTouch.tap,
  );

  final NumerTouch touch;

  @override
  void paintFeature(Canvas canvas, Matrix4 transform) {}

  @override
  void confirm() {
    super.confirm();
    NumerFeedback.play(touch);
  }
}

class TapSplashFactory extends InteractiveInkFeatureFactory {
  const TapSplashFactory(this.touch);

  final NumerTouch touch;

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
    touch: touch,
    onRemoved: onRemoved,
  );
}
