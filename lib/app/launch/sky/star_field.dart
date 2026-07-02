import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:numer_app/app/launch/sky/sky_frame.dart';
import 'package:numer_app/app/launch/sky/sky_math.dart';
import 'package:numer_app/app/launch/sky/sky_palette.dart';

const outsideStars = 480;
const insideStars = 760;
const _streaks = 1700;
const _shades = 5;

// scattered stars: far ones around the galaxy, or the sky inside it
class StarField {
  StarField(this._count, double width, double height, int seed)
    : _x = Float32List(_count),
      _y = Float32List(_count),
      _size = Float32List(_count),
      _light = Float32List(_count),
      _phase = Float32List(_count) {
    final random = Random(seed);
    for (var i = 0; i < _count; i++) {
      _x[i] = (random.nextDouble() - 0.5) * width;
      _y[i] = (random.nextDouble() - 0.5) * height;
      _size[i] = 0.55 + pow(random.nextDouble(), 6) * 1.6;
      _light[i] = 0.35 + random.nextDouble() * 0.75;
      _phase[i] = random.nextDouble();
    }
  }

  final int _count;
  final Float32List _x;
  final Float32List _y;
  final Float32List _size;
  final Float32List _light;
  final Float32List _phase;

  void paint(SkyFrame frame, {required double zoom, required double show}) {
    if (show <= 0) return;
    final t = frame.t;
    final colours = frame.palette.field;
    final turn = t * 0.012;
    final cosTurn = cos(turn), sinTurn = sin(turn);
    for (var i = 0; i < _count; i++) {
      final phase = _phase[i];
      final k = zoom * (1 + t * 0.018 * phase) * frame.spread;
      final x = _x[i] * k, y = _y[i] * k;
      final twinkle = 0.72 + 0.28 * sin(t * (1.6 + phase * 3) + phase * 40);
      final colour = i % 25 == 0
          ? warmColour
          : (phase * (colourSteps - 1)).round();
      frame.star(
        x * cosTurn - y * sinTurn,
        x * sinTurn + y * cosTurn,
        _size[i],
        _light[i] * twinkle * show * smooth(phase * 0.7, phase * 0.7 + 0.7, t),
        colours[colour],
      );
    }
  }
}

// stars in the space in front of the galaxy, drawn as short thin lines
class Streaks {
  Streaks() {
    final random = Random(5);
    for (var i = 0; i < _streaks; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final radius = 16 + sqrt(random.nextDouble()) * 480;
      _stars[i * 4] = cos(angle) * radius;
      _stars[i * 4 + 1] = sin(angle) * radius;
      _stars[i * 4 + 2] = -2400 + random.nextDouble() * 6400;
      _stars[i * 4 + 3] = random.nextDouble();
    }
  }

  final _stars = Float32List(_streaks * 4);
  final _points = [for (var i = 0; i < _shades; i++) Float32List(_streaks * 8)];
  final _used = Int32List(_shades);
  final _paint = Paint()..strokeWidth = 0.8;

  void paint(SkyFrame frame) {
    final t = frame.t;
    final show = seg(t, 1.7, 2.5) * (1 - seg(t, 3.3, 4));
    if (show <= 0) return;
    final head = cameraAt(t);
    final tail = cameraAt(t - 0.05) + 1.5;
    _used.fillRange(0, _shades, 0);
    for (var i = 0; i < _stars.length; i += 4) {
      final depth = _stars[i + 2];
      final front = head + depth;
      if (front < 4 || tail + depth > 3600) continue;
      final alpha =
          smooth(4, 60, front) *
          (1 - smooth(500, 3600, front)) *
          show *
          (0.25 + 0.75 * _stars[i + 3]);
      _addLine(frame, i, 620 / front, 620 / (tail + depth), alpha);
    }
    _flush(frame);
  }

  // two halves of a line fade it out towards its tail
  void _addLine(SkyFrame frame, int i, double near, double far, double alpha) {
    final shade = (alpha * _shades).floor();
    if (shade < 1) return;
    final x = _stars[i] * frame.spread, y = _stars[i + 1] * frame.spread;
    if (!frame.sees(x * far, y * far)) return;
    final middle = (near + far) / 2;
    _addHalf(min(shade, _shades - 1), x, y, near, middle);
    _addHalf(shade ~/ 2, x, y, middle, far);
  }

  void _addHalf(int shade, double x, double y, double from, double to) {
    final at = _used[shade];
    _points[shade]
      ..[at] = x * from
      ..[at + 1] = y * from
      ..[at + 2] = x * to
      ..[at + 3] = y * to;
    _used[shade] = at + 4;
  }

  void _flush(SkyFrame frame) {
    final palette = frame.palette;
    final colour = Color.lerp(palette.mid, palette.core, 0.5)!;
    _paint.blendMode = palette.blend;
    for (var i = 0; i < _shades; i++) {
      if (_used[i] == 0) continue;
      final alpha = (i + 0.6) / _shades * palette.strength * frame.light;
      _paint.color = colour.withValues(alpha: alpha);
      frame.canvas.drawRawPoints(
        PointMode.lines,
        Float32List.sublistView(_points[i], 0, _used[i]),
        _paint,
      );
    }
  }
}
