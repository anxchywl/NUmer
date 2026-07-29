import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/jiggle.dart';

const habitLiftScale = 1.03;
const _hiddenScale = 0.96;

// where a row is right now, springs move it without a rebuild
class HabitRowMotion {
  HabitRowMotion(TickerProvider vsync, double top)
    : y = AnimationController.unbounded(vsync: vsync, value: top),
      scale = AnimationController.unbounded(vsync: vsync, value: 1),
      lift = AnimationController.unbounded(vsync: vsync, value: 0),
      opacity = AnimationController.unbounded(vsync: vsync, value: 0);

  // the angle of a wide tile on home
  final sway = JiggleSway.random(const Size(354, 80));
  final AnimationController y;
  final AnimationController scale;
  final AnimationController lift;
  final AnimationController opacity;

  late final Listenable all = Listenable.merge([y, scale, lift, opacity]);

  bool isShown = false;
  double target = 0;

  void show(double top, {required bool isReduced, bool isFirst = false}) {
    final wasShown = isShown;
    isShown = true;
    if (isFirst || isReduced) {
      y.value = target = top;
      scale.value = 1;
      if (isFirst) {
        opacity.value = 1;
      } else if (!wasShown) {
        opacity.springTo(1, NumerSpring.exit);
      }
      return;
    }
    if (!wasShown) {
      if (opacity.value <= 0) y.value = top;
      opacity.springTo(1, NumerSpring.exit);
      scale
        ..value = _hiddenScale
        ..springTo(1, NumerSpring.release);
    }
    moveTo(top);
  }

  void moveTo(double top) {
    if (target == top && (y.isAnimating || y.value == top)) return;
    target = top;
    y.springTo(top, NumerSpring.reflow, velocity: y.velocity);
  }

  TickerFuture hide({required bool isReduced}) {
    isShown = false;
    if (!isReduced) scale.springTo(_hiddenScale, NumerSpring.exit);
    return opacity.springTo(0, NumerSpring.exit);
  }

  void raise({required bool isReduced}) {
    lift.springTo(1, NumerSpring.pop);
    if (!isReduced) {
      scale.springTo(habitLiftScale, NumerSpring.pop, velocity: scale.velocity);
    }
  }

  TickerFuture settle(double top, double velocity, {required bool isReduced}) {
    target = top;
    lift.springTo(0, NumerSpring.settle);
    if (isReduced) {
      scale.value = 1;
      y.value = top;
      return TickerFuture.complete();
    }
    scale.springTo(1, NumerSpring.settle, velocity: scale.velocity);
    return y.springTo(top, NumerSpring.settle, velocity: velocity);
  }

  void dispose() {
    for (final controller in [y, scale, lift, opacity]) {
      controller.dispose();
    }
  }
}
