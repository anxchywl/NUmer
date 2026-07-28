import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/jiggle.dart';

import 'home_widget.dart';

const _fade = Duration(milliseconds: 200);

// where a tile is right now, in grid units: springs move it without a rebuild
class HomeTileMotion {
  HomeTileMotion(this._vsync, Rect rect, {bool visible = true})
    : _target = rect,
      sway = JiggleSway.random(rect.size) {
    x = _spring(rect.left);
    y = _spring(rect.top);
    width = _spring(rect.width);
    height = _spring(rect.height);
    scale = _spring(1);
    lift = _spring(0);
    opacity = _spring(visible ? 1 : 0);
  }

  final TickerProvider _vsync;
  final _all = <AnimationController>[];
  Rect _target;
  JiggleSway sway;

  late final AnimationController x;
  late final AnimationController y;
  late final AnimationController width;
  late final AnimationController height;
  late final AnimationController scale;
  late final AnimationController lift;
  late final AnimationController opacity;

  late final Listenable placement = Listenable.merge([
    x,
    y,
    width,
    height,
    scale,
  ]);
  late final Listenable shape = Listenable.merge([width, height, lift]);

  Rect get target => _target;
  Rect get rect => Rect.fromLTWH(x.value, y.value, width.value, height.value);

  AnimationController _spring(double value) {
    final controller = AnimationController.unbounded(
      vsync: _vsync,
      value: value,
    );
    _all.add(controller);
    return controller;
  }

  // the size always follows, the place only when nobody holds the tile
  void moveTo(Rect rect, {required bool reduced, bool held = false}) {
    if (rect == _target) return;
    if (rect.size != _target.size) sway = JiggleSway.random(rect.size);
    final moves = !held && rect.topLeft != _target.topLeft;
    _target = rect;
    if (reduced) {
      width.value = rect.width;
      height.value = rect.height;
      if (!moves) return;
      x.value = rect.left;
      y.value = rect.top;
      if (opacity.value > 0) fadeIn();
      return;
    }
    _follow(width, rect.width);
    _follow(height, rect.height);
    if (!moves) return;
    _follow(x, rect.left);
    _follow(y, rect.top);
  }

  void _follow(AnimationController controller, double to) => controller
      .springTo(to, NumerSpring.reflow, velocity: controller.velocity);

  void hold(Offset at) {
    x.value = at.dx;
    y.value = at.dy;
  }

  TickerFuture settle(Offset velocity, {required bool reduced}) {
    lift.springTo(0, NumerSpring.settle);
    if (reduced) {
      scale.value = 1;
      hold(_target.topLeft);
      return TickerFuture.complete();
    }
    scale.springTo(1, NumerSpring.settle, velocity: scale.velocity);
    x.springTo(_target.left, NumerSpring.settle, velocity: velocity.dx);
    return y.springTo(_target.top, NumerSpring.settle, velocity: velocity.dy);
  }

  void raise(double to, {required bool reduced}) {
    lift.springTo(1, NumerSpring.pop);
    if (!reduced) scaleTo(to, NumerSpring.pop);
  }

  void rest() {
    lift.springTo(0, NumerSpring.exit);
    scaleTo(1, NumerSpring.release);
  }

  void scaleTo(double to, NumerSpring spring) =>
      scale.springTo(to, spring, velocity: scale.velocity);

  void fadeIn() {
    opacity.value = 0;
    opacity.animateTo(1, duration: _fade, curve: Curves.easeOut);
  }

  TickerFuture leave({required bool reduced}) {
    if (!reduced) scaleTo(0.8, NumerSpring.exit);
    return opacity.springTo(0, NumerSpring.exit);
  }

  void dispose() {
    for (final controller in _all) {
      controller.dispose();
    }
  }
}

// a wide tile grows less, its edges travel further
double homeLiftScale(HomeWidgetSize size) =>
    size == HomeWidgetSize.small ? 1.05 : 1.03;

double homeMenuScale(HomeWidgetSize size) =>
    size == HomeWidgetSize.small ? 1.04 : 1.03;
