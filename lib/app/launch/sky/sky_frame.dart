import 'dart:math';
import 'dart:ui';

import 'package:numer_app/app/launch/sky/sky_math.dart';
import 'package:numer_app/app/launch/sky/sky_palette.dart';
import 'package:numer_app/app/launch/sky/star_sprites.dart';

// the smallest star still covers a pixel, a smaller one only gets fainter
const _smallest = 1.7;
const _faintest = 0.012;

// what every layer needs to draw one moment, the canvas starts at the centre
class SkyFrame {
  SkyFrame({
    required this.canvas,
    required this.size,
    required this.t,
    required this.turned,
    required this.light,
    required this.palette,
    required this.batch,
  });

  final Canvas canvas;
  final Size size;
  final double t;
  final double turned;
  final double light;
  final SkyPalette palette;
  final StarBatch batch;

  static Offset centreOf(Size size) =>
      Offset(size.width / 2, size.height * boardCentreY / boardHeight);

  // the galaxy and the letter keep their shape on any screen
  late final double unit = min(
    1.4,
    min(size.width / boardWidth, size.height / boardHeight),
  );

  // the open sky always reaches the corners
  late final double spread = max(
    size.width / boardWidth,
    size.height / boardHeight,
  );

  late final double _right = size.width / 2 + 20;
  late final double _top = -centreOf(size).dy - 20;
  late final double _bottom = size.height + _top + 40;

  bool sees(double x, double y) =>
      x > -_right && x < _right && y > _top && y < _bottom;

  void star(double x, double y, double radius, double alpha, int rgb) {
    final wanted = radius * 3.2;
    final drawn = max(wanted, _smallest);
    final shade = alpha * light * palette.strength * 1.25;
    final faint = shade * (wanted * wanted) / (drawn * drawn);
    if (faint < _faintest || !sees(x, y)) return;
    batch.add(x, y, drawn * unit, withLight(rgb, faint), flare: radius > 1.55);
  }
}
