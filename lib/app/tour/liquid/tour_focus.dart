import 'package:flutter/widgets.dart';

import 'tour_liquid.dart';

// holds the frame on what the tour shows, so it never lags behind the screen
class TourFocus {
  TourFocus(this._liquid, {required this.boundsOf}) {
    _liquid.addListener(_follow);
  }

  final TourLiquid _liquid;
  final Rect? Function(BuildContext?) boundsOf;
  BuildContext? _shown;
  double _radius = 0;
  Rect? target;

  void open(Rect rect, double radius, {BuildContext? shown}) {
    _shown = shown;
    _radius = radius;
    target = rect;
    _liquid.open(rect, radius: radius);
  }

  void release() {
    if (target case final rect?) _liquid.drop(rect.center);
    _shown = null;
    target = null;
  }

  void rest() => _shown = null;

  void _follow() {
    final was = target;
    if (_shown == null || was == null) return;
    final now = boundsOf(_shown);
    if (now == null) return release();
    if (now == was) return;
    final change =
        (now.width - was.width).abs() + (now.height - was.height).abs();
    if (change < 1) {
      _liquid.carry(now.center - was.center);
      target = now;
    } else {
      open(now, _radius, shown: _shown);
    }
  }
}
