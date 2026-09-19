import 'dart:math';
import 'dart:typed_data';

import 'package:numer_app/app/launch/sky/sky_frame.dart';
import 'package:numer_app/app/launch/sky/sky_math.dart';
import 'package:numer_app/app/launch/sky/sky_palette.dart';

const outsideStars = 480;

// scattered far stars around the galaxy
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

  void paint(SkyFrame frame, {required double zoom}) {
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
        _light[i] * twinkle * smooth(phase * 0.7, phase * 0.7 + 0.7, t),
        colours[colour],
      );
    }
  }
}
