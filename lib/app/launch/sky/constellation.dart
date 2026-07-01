import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:numer_app/app/launch/sky/sky_frame.dart';
import 'package:numer_app/app/launch/sky/sky_math.dart';
import 'package:numer_app/app/launch/sky/sky_palette.dart';

// ten stars of a thin n, the pen goes up, across and up again
const _stars = [
  Offset(136, 481),
  Offset(131, 424),
  Offset(139, 374),
  Offset(134, 318),
  Offset(171, 372),
  Offset(217, 431),
  Offset(256, 484),
  Offset(251, 429),
  Offset(260, 372),
  Offset(254, 316),
];
const _reached = [0, 0.11, 0.2, 0.3, 0.42, 0.57, 0.7, 0.8, 0.9, 1];
const _sizes = [2.9, 1.7, 2.1, 3.3, 1.8, 2.3, 3.0, 1.8, 2.0, 3.1];
const _warmStar = 5;

// like on a star map, a line stops just short of each star
const _gap = 5.5;
const _lineWidth = 0.9;
const _leaves = 5.45;
const _travels = 1.35;
const _mostOutlines = 8;
const _steps = 96;

double _ease(double k) => inOut(k.clamp(0.0, 1.0));

Offset _atCentre(Offset board) =>
    board - const Offset(boardCentreX, boardCentreY);

// a move that bends on its way instead of going straight
Offset _curl(Offset from, Offset to, double k, double bend) {
  if (k <= 0) return from;
  final d = from - to;
  final angle = sin(k * pi) * bend;
  final c = cos(angle), s = sin(angle);
  return to + Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c) * (1 - k);
}

class Constellation {
  final _line = Paint()..style = PaintingStyle.stroke;
  final _points = Float32List((_steps + 1) * 2);
  List<RRect>? _seen;
  List<_Outline> _outlines = const [];

  // outlines are in the canvas' own coordinates, around the centre
  void paint(SkyFrame frame, {required double zoom, List<RRect>? outlines}) {
    if (outlines != null && !identical(outlines, _seen)) {
      _seen = outlines;
      _outlines = [
        for (final outline in outlines.take(_mostOutlines)) _Outline(outline),
      ];
    }
    final scale = zoom * frame.unit;
    _paintLetter(frame, scale);
    for (var i = 0; i < _outlines.length; i++) {
      _paintThread(frame, _outlines[i], i * 0.07, scale);
    }
    _addStars(frame, scale);
  }

  Color _colour(SkyFrame frame, double alpha) => Color.lerp(
    frame.palette.mid,
    frame.palette.outer,
    0.3,
  )!.withValues(alpha: alpha * frame.light * (frame.palette.dark ? 0.75 : 1));

  void _paintLetter(SkyFrame frame, double scale) {
    final t = frame.t;
    final drawn = sine(seg(t, 4.2, 5.25));
    final left = 1 - _ease((t - _leaves) / (_outlines.isEmpty ? 1.1 : 0.7));
    if (drawn <= 0 || left <= 0) return;
    _line
      ..strokeWidth = _lineWidth
      ..blendMode = frame.palette.blend
      ..color = _colour(frame, 0.7 * left);
    for (var i = 0; i < _stars.length - 1; i++) {
      final from = _atCentre(_stars[i]), to = _atCentre(_stars[i + 1]);
      final gap = _gap / (to - from).distance;
      final part = seg(drawn, _reached[i] * 1.0, _reached[i + 1] * 1.0);
      final end = min(part, 1 - gap);
      if (end <= gap) continue;
      frame.canvas.drawLine(
        Offset.lerp(from, to, gap)! * scale,
        Offset.lerp(from, to, end)! * scale,
        _line,
      );
    }
  }

  void _paintThread(
    SkyFrame frame,
    _Outline outline,
    double wait,
    double scale,
  ) {
    final t = frame.t;
    final k = _ease((t - _leaves - wait) / _travels);
    final alpha =
        smooth(0, 0.25, k) * 0.6 * (1 - smooth(6.85, 7.45, t - wait / 2));
    if (alpha <= 0) return;
    final bend = sin(k * pi) * 0.2;
    final c = cos(bend) * (1 - k), s = sin(bend) * (1 - k);
    for (var i = 0; i <= _steps; i++) {
      final to = outline.points[i];
      final d = _penPath[i] * scale - to;
      _points[i * 2] = to.dx + d.dx * c - d.dy * s;
      _points[i * 2 + 1] = to.dy + d.dx * s + d.dy * c;
    }
    _line
      ..strokeWidth = _lineWidth
      ..blendMode = frame.palette.blend
      ..color = _colour(frame, alpha);
    frame.canvas.drawRawPoints(PointMode.polygon, _points, _line);
  }

  void _addStars(SkyFrame frame, double scale) {
    final t = frame.t;
    final show = sine(seg(t, 2.95, 3.6));
    if (show <= 0) return;
    final sweep = 1.1 * sine(seg(t, 4.2, 5.25));
    for (var i = 0; i < _stars.length; i++) {
      final angle = i * 2.4 + 0.6;
      final start = Offset(
        cos(angle) * (120 + i * 7),
        sin(angle) * (190 + i * 16),
      );
      final phase = ((i * 7) % 10) / 10;
      final home = _ease((t - 3.15 - _reached[i] * 0.4 - phase * 0.3) / 1.15);
      final away = _ease((t - _leaves - 0.03 * i) / _travels);
      final from = _curl(
        start * scale,
        _atCentre(_stars[i]) * scale,
        home,
        1.1 * (phase - 0.25),
      );
      final at = _curl(from, _cornerFor(i, from), away, 0.2);
      // each star flares once when the line reaches it
      final flare = exp(-pow((sweep - _reached[i]) / 0.07, 2)) * home;
      final size =
          lerp(_sizes[i] * 0.8, _sizes[i], home) *
          (1 - 0.55 * away) *
          (1 + 0.6 * flare);
      final gone = smooth(6.85 + 0.015 * i, 7.5 + 0.015 * i, t);
      final colour = i == _warmStar
          ? warmColour
          : (_reached[i] * 0.6 * (colourSteps - 1)).round();
      frame.star(
        at.dx,
        at.dy,
        size,
        show * (1 - gone),
        frame.palette.field[colour],
      );
    }
  }

  // without outlines the letter drifts apart where it stands
  Offset _cornerFor(int i, Offset from) {
    if (_outlines.isEmpty) return from * 1.6;
    return _outlines[(i ~/ 2) % _outlines.length].corners[(i * 3) % 4];
  }
}

final List<Offset> _penPath = [
  for (var i = 0; i <= _steps; i++) _penAt(i / _steps),
];

Offset _penAt(double u) {
  var i = 0;
  while (i < _reached.length - 2 && u > _reached[i + 1]) {
    i++;
  }
  final k = (u - _reached[i]) / (_reached[i + 1] - _reached[i]);
  return _atCentre(Offset.lerp(_stars[i], _stars[i + 1], k)!);
}

// the left stroke becomes the left side, the diagonal the top and right one,
// and the last stroke lies down along the bottom
class _Outline {
  _Outline(RRect box) {
    final path = Path()..addRRect(box);
    final metric = path.computeMetrics().first;
    final length = metric.length;
    Offset at(double part) =>
        metric.getTangentForOffset(part % 1 * length)!.position;
    double nearest(Offset corner) {
      var best = 0.0;
      var least = double.infinity;
      for (var i = 0; i < 200; i++) {
        final away = (at(i / 200) - corner).distanceSquared;
        if (away < least) {
          least = away;
          best = i / 200;
        }
      }
      return best;
    }

    final topLeft = nearest(box.outerRect.topLeft);
    double after(double part) => (part - topLeft) % 1;
    final bottomRight = after(nearest(box.outerRect.bottomRight));
    final bottomLeft = after(nearest(box.outerRect.bottomLeft));
    points = [
      for (var i = 0; i <= _steps; i++)
        at(topLeft + _along(i / _steps, bottomRight, bottomLeft)),
    ];
    corners = [
      box.outerRect.bottomLeft,
      box.outerRect.topLeft,
      box.outerRect.topRight,
      box.outerRect.bottomRight,
    ];
  }

  late final List<Offset> points;
  late final List<Offset> corners;

  static double _along(double u, double bottomRight, double bottomLeft) {
    if (u < 0.3) return lerp(bottomLeft, 1, u / 0.3);
    if (u < 0.7) return 1 + lerp(0, bottomRight, (u - 0.3) / 0.4);
    return 1 + lerp(bottomRight, bottomLeft, (u - 0.7) / 0.3);
  }
}
