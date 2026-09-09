import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import 'svg_path.dart';

// where a moment falls between two values
typedef Stretch = ({int from, int to, double t});

// values over a loop, times run from 0 to 1
class Timeline {
  const Timeline({
    required this.times,
    required this.period,
    this.phase = 0,
    this.delay = 0,
    this.curve = Curves.linear,
    this.isStepped = false,
  });

  final List<double> times;
  final double period;
  final double phase;
  final double delay;
  final Curve curve;
  final bool isStepped;

  Stretch at(double seconds) {
    if (seconds < delay) return (from: 0, to: 0, t: 0);
    final now = (seconds - delay + phase) / period % 1;
    var i = times.length - 1;
    while (i > 0 && times[i] > now) {
      i--;
    }
    if (isStepped || i == times.length - 1) return (from: i, to: i, t: 0);
    final t = (now - times[i]) / (times[i + 1] - times[i]);
    return (from: i, to: i + 1, t: curve.transform(t.clamp(0, 1)));
  }
}

class Numbers {
  const Numbers(this.timeline, this.values);

  final Timeline timeline;
  final List<List<double>> values;

  List<double> at(double seconds) {
    final (:from, :to, :t) = timeline.at(seconds);
    if (from == to) return values[from];
    return [
      for (final (i, value) in values[from].indexed)
        value + (values[to][i] - value) * t,
    ];
  }
}

class Shapes {
  const Shapes(this.timeline, this.values);

  final Timeline timeline;
  final List<SvgPath> values;

  SvgPath at(double seconds) {
    final (:from, :to, :t) = timeline.at(seconds);
    return from == to
        ? values[from]
        : SvgPath.lerp(values[from], values[to], t);
  }
}

enum TransformKind { translate, rotate, scale }

const _radian = 3.141592653589793 / 180;

// one step of an svg transform, missing numbers follow the svg rules
void applyTransform(Matrix4 matrix, TransformKind kind, List<double> v) {
  switch (kind) {
    case TransformKind.translate:
      matrix.translateByDouble(v[0], v.length > 1 ? v[1] : 0, 0, 1);
    case TransformKind.rotate:
      final (x, y) = v.length > 2 ? (v[1], v[2]) : (0.0, 0.0);
      matrix
        ..translateByDouble(x, y, 0, 1)
        ..rotateZ(v[0] * _radian)
        ..translateByDouble(-x, -y, 0, 1);
    case TransformKind.scale:
      matrix.scaleByDouble(v[0], v.length > 1 ? v[1] : v[0], 1, 1);
  }
}

// a small habit, every pose is x, y, turn, width, height and opacity
class Habit {
  const Habit(this.poses, {this.isFading = false});

  final Numbers poses;
  final bool isFading;
}

const _still = [0.0, 0.0, 0.0, 1.0, 1.0, 1.0];

List<double> _pose({
  double x = 0,
  double y = 0,
  double turn = 0,
  double width = 1,
  double height = 1,
  double opacity = 1,
}) => [x, y, turn, width, height, opacity];

Habit _swing(List<List<double>> poses, {double delay = 0}) => Habit(
  Numbers(
    Timeline(
      times: const [0, .5, 1],
      period: 3.6,
      delay: delay,
      curve: Curves.easeInOut,
    ),
    poses,
  ),
);

typedef Between = double Function(double low, double high, int salt);

// how each named part moves, the times differ from monster to monster
Map<String, Habit> monsterHabits(Between between) {
  final breath = _pose(width: 1.01, height: .982);
  final (left, right) = (_pose(turn: -3), _pose(turn: 3));
  final shut = _pose(height: .06);
  final (ahead, aside) = (_pose(x: 3, y: .5), _pose(x: -3, y: -.5));
  final (out, back) = (_pose(turn: 14), _pose(turn: -8));
  final lifted = _pose(y: -5);
  return {
    'f': _swing([_still, breath, _still]),
    't': _swing([left, right, left], delay: .25),
    't u': _swing([left, right, left], delay: .45),
    'h': _swing([_still, _pose(y: 1.2, turn: .8), _still], delay: .15),
    'e': Habit(
      Numbers(
        Timeline(
          times: const [0, .9, .915, .93, .95, .965, .98, 1],
          period: between(4, 7, 37),
          phase: between(0, 4, 29),
        ),
        [_still, _still, shut, _still, _still, shut, _still, _still],
      ),
    ),
    'l': Habit(
      Numbers(
        Timeline(
          times: const [0, .52, .56, .68, .72, .84, .88, 1],
          period: between(7, 11, 53),
          phase: between(0, 7, 43),
          curve: const Cubic(.3, 0, .2, 1),
        ),
        [_still, _still, ahead, ahead, aside, aside, _still, _still],
      ),
    ),
    'v': Habit(
      Numbers(
        Timeline(
          times: const [0, .6, .66, .72, .78, .84, .9, 1],
          period: between(5, 8, 71),
          phase: between(0, 5, 61),
          curve: Curves.easeInOut,
        ),
        [_still, _still, out, back, out, back, out, _still],
      ),
    ),
    'k': Habit(
      Numbers(
        const Timeline(
          times: [0, .62, .7, .84, 1],
          period: 7,
          curve: Curves.easeInOut,
        ),
        [_still, _still, lifted, lifted, _still],
      ),
    ),
    's': Habit(
      Numbers(
        const Timeline(times: [0, .4, 1], period: 3, curve: Curves.easeInOut),
        [
          _pose(y: 3, opacity: 0),
          _pose(y: -.2, opacity: .8),
          _pose(y: -5, opacity: 0),
        ],
      ),
      isFading: true,
    ),
  };
}
