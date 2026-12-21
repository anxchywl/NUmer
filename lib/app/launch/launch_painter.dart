import 'dart:math';

import 'package:flutter/material.dart';

import 'launch_controller.dart';
import 'liquid_mark.dart';

const _white = Color.from(alpha: 1, red: 1, green: 1, blue: 1);

class LaunchPainter extends CustomPainter {
  LaunchPainter({
    required this.controller,
    required this.splash,
    required this.accent,
  }) : _water = _Fade(accent),
       _page = _Fade(splash),
       _letter = _Fade(_markColor(accent, controller.scheme)),
       super(repaint: controller);

  final LaunchController controller;
  final Color splash;
  final Color accent;
  final _Fade _water;
  final _Fade _page;
  final _Fade _letter;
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
    if (controller.isReduced || t == 0 || level - amplitude >= half) return;

    canvas.save();
    canvas.translate(size.width * 0.5, half);
    _paint.color = _water.at(controller.light);
    if (full) {
      canvas.drawPaint(_paint);
    } else {
      if (exit > 0) {
        // the water leaves upwards, so what is left hangs from the top
        final foot = half + 52 - drain * (size.height + 104);
        final swell = 34 * sin(pi * drain);
        _surface(size.width * 0.5, -half, foot, swell, phase);
      } else {
        _surface(size.width * 0.5, half, level, amplitude, phase);
      }
      canvas.drawPath(_wave, _paint);
    }
    if (level < 110 && exit < 0.28 && (t >= 0.62 || level - amplitude < 76)) {
      _paint.color = _letter.at(
        controller.light * (1 - smooth(0.08, 0.28, exit)),
      );
      if (!full && (exit > 0 || _paintNeedsClip)) canvas.clipPath(_wave);
      if (t < 0.62) {
        canvas.scale(markScale);
        _mark.drawRising(canvas, _paint, t, level, amplitude, phase);
      } else {
        final breath = controller.breath;
        canvas.scale(1 + 0.024 * breath);
        canvas.translate(0, -150 * drain - 3 * breath);
        canvas.scale(
          markScale * (1 + 0.18 * drain),
          markScale * (1 - 0.55 * drain),
        );
        _mark.drawReleased(canvas, _paint, t, breath, drain);
      }
    }
    canvas.restore();
  }

  // white on white can share the wave edge without a second antialias pass
  bool get _paintNeedsClip =>
      splash != _white || _letter.at(1) != _white || controller.light < 1;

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
      old.accent != accent;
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
