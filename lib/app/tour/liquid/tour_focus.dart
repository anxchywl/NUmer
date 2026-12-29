import 'package:flutter/widgets.dart';

import '../stage/tour_direction.dart';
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
  bool _points = false;

  void show(TourCue cue, Rect rect, {required bool points}) => cue.isSheet
      ? _uncover(rect)
      : open(rect, cue.radius, shown: cue.target, points: points);

  void open(
    Rect rect,
    double radius, {
    BuildContext? shown,
    bool points = false,
    bool isSame = false,
  }) {
    _shown = shown;
    _points = points;
    _radius = radius;
    target = rect;
    if (points) {
      _liquid.point(rect.center);
    } else {
      _liquid.open(rect, radius: radius, isSame: isSame);
    }
  }

  void release() {
    if (target case final rect?) _liquid.drop(rect.center);
    _shown = null;
    target = null;
  }

  // a whole sheet shows itself, a frame would stick out above it
  void _uncover(Rect rect) {
    _shown = null;
    target = rect;
    _liquid.clear(rect.center);
  }

  void rest() => _shown = null;

  void _follow() {
    final was = target;
    if (_shown == null || was == null) return;
    final now = boundsOf(_shown);
    // a cursor stays where it pressed until it is needed elsewhere
    if (now == null) return _points ? rest() : release();
    if (now == was) return;
    final change =
        (now.width - was.width).abs() + (now.height - was.height).abs();
    if (_points || change < 1) {
      _liquid.carry(now.center - was.center);
      target = now;
    } else {
      open(now, _radius, shown: _shown, isSame: true);
    }
  }
}
