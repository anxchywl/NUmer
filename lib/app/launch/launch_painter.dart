import 'dart:math';

import 'package:flutter/material.dart';

import 'launch_controller.dart';
import 'liquid_mark.dart';

// the dot sinks into the letter and comes free while the water passes
const _dipFrom = 0.24;
const _dipTo = 0.7;

// how far the water lifts the letter
const _float = 12.0;

const _white = Color.from(alpha: 1, red: 1, green: 1, blue: 1);

class LaunchPainter extends CustomPainter {
  LaunchPainter({
    required this.controller,
    required this.splash,
    required this.accent,
    required this.mark,
  }) : _page = _Fade(splash),
       _letter = _markColor(accent, controller.scheme),
       super(repaint: controller);

  final LaunchController controller;
  final Color splash;
  final Color accent;

  // the letter of the native splash, which the first frame repeats
  final Color mark;
  final _Fade _page;
  final Color _letter;
  final _paint = Paint();
  final _wave = Path();
  final _mark = LiquidMark();
  Rect? _bounds;

  // same contrast cutoff as the launcher icons for very pale accents
  static Color _markColor(Color accent, ColorScheme scheme) {
    if (1.05 / (accent.computeLuminance() + 0.05) >= 2.2) return _white;
    return scheme.brightness == Brightness.dark
        ? scheme.surface
        : scheme.onSurface;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = controller.t;
    final exit = controller.drainTime;
    if (exit >= 0.49) return;
    final half = size.height * 0.5;
    final drain = smooth(0, 0.49, exit);
    final gone = drain * (size.height + 104);
    final rise = max(0.0, 1 - t / 0.27);
    final level =
        85 +
        (half - 47) * rise * rise * rise -
        172 * smooth(0.15, 0.575, t) -
        (half - 44) * smooth(0.48, 0.745, t);
    final amplitude = 25 * sin(pi * min(1.0, t / 0.66));
    final phase = t * 6 + exit * 8;
    final full = exit == 0 && level + amplitude <= -half;
    if (!full && exit == 0 && controller.veil > 0) {
      if (_bounds?.width != size.width || _bounds?.height != size.height) {
        _bounds = Offset.zero & size;
      }
      canvas.drawRect(_bounds!, _paint..color = _page.at(controller.veil));
    }
    // the first frame of the leaving still shows the full water
    if (!controller.isLeaving && controller.veil == 0) return;

    canvas.save();
    canvas.translate(size.width * 0.5, half);
    final isMoving = t > _dipFrom && t < _dipTo;
    if (isMoving) {
      final dip = sin(pi * (t - _dipFrom) / (_dipTo - _dipFrom));
      _mark.shape(markFree + (markSunk - markFree) * dip);
    }
    if (!full && exit == 0) {
      final own = Color.lerp(mark, accent, smooth(0, 0.25, t))!;
      _paint.color = own.withValues(alpha: own.a * controller.veil);
      _drawMark(canvas, t, 0, isMoving: isMoving);
    }
    if (!controller.isReduced && level - amplitude < half) {
      _paint.color = accent;
      if (full) {
        canvas.drawPaint(_paint);
      } else {
        if (exit > 0) {
          // the water leaves upwards, so what is left hangs from the top
          final foot = half + 52 - gone;
          final swell = 34 * sin(pi * drain);
          _surface(size.width * 0.5, -half, foot, swell, phase);
        } else {
          _surface(size.width * 0.5, half, level, amplitude, phase);
        }
        canvas.drawPath(_wave, _paint);
        canvas.clipPath(_wave);
      }
      // only the part of the letter under water has the colour of the icon's letter
      _paint.color = _letter;
      _drawMark(canvas, t, gone, isMoving: isMoving);
    }
    canvas.restore();
  }

  void _drawMark(
    Canvas canvas,
    double t,
    double gone, {
    required bool isMoving,
  }) {
    final breath = controller.breath;
    final scale = 1 + 0.024 * breath;
    final float = _float * sin(pi * smooth(0.22, 0.8, t));
    canvas.save();
    canvas.scale(scale);
    // the water carries the letter away in one piece
    canvas.translate(0, -gone / scale - 3 * breath - float);
    canvas.scale(markScale);
    if (isMoving) {
      _mark.drawShape(canvas, _paint);
    } else {
      _mark.drawReleased(canvas, _paint, breath);
    }
    canvas.restore();
  }

  void _surface(
    double width,
    double edge,
    double level,
    double a,
    double phase,
  ) {
    final beyond = edge + 8 * edge.sign;
    _wave.reset();
    _wave.moveTo(-width - 8, beyond);
    for (double x = -width - 8; x < width + 16; x += 8) {
      _wave.lineTo(x, level + a * sin(x * 0.016 + phase));
    }
    _wave.lineTo(width + 8, beyond);
    _wave.close();
  }

  @override
  bool shouldRepaint(LaunchPainter old) =>
      old.controller != controller ||
      old.splash != splash ||
      old.accent != accent ||
      old.mark != mark;
}

class _Fade {
  _Fade(Color color)
    : _colors = List.generate(
        65,
        (i) => color.withValues(alpha: i / 64),
        growable: false,
      );

  final List<Color> _colors;
  Color at(double opacity) => _colors[(opacity * 64).round()];
}
