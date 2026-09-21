import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// lengths are for an avatar of 32, the canvas starts at its centre
const streakRing = 19.0;
const _shotEvery = 4.5;
const _shotTime = 1.1;
const _specks = 18;
const _firstSpecks = 5;
const _armDots = 11;

class StreakColors {
  const StreakColors({
    required this.star,
    required this.track,
    required this.gold,
    required this.shine,
    required this.shade,
  });

  factory StreakColors.of(BuildContext context) {
    final theme = Theme.of(context);
    return StreakColors(
      star: theme.colorScheme.primary,
      track: theme.colorScheme.surfaceContainerHighest,
      gold: theme.extension<NumerColors>()!.gold,
      shine: theme.brightness == Brightness.light
          ? theme.colorScheme.onPrimary
          : theme.colorScheme.inverseSurface,
      shade: theme.colorScheme.shadow,
    );
  }

  final Color star;
  final Color track;
  final Color gold;

  // what a colour is mixed with for its light and its dark side
  final Color shine;
  final Color shade;

  @override
  bool operator ==(Object other) =>
      other is StreakColors &&
      other.star == star &&
      other.track == track &&
      other.gold == gold &&
      other.shine == shine &&
      other.shade == shade;

  @override
  int get hashCode => Object.hash(star, track, gold, shine, shade);
}

// one moment of the stars, each level adds a piece and keeps the ones before
class StreakSky {
  StreakSky({
    required this.canvas,
    required this.t,
    required this.level,
    required this.colors,
    required double light,
    required this.shown,
    required this.weight,
  }) : light = light * shown;

  final Canvas canvas;
  final double t;

  // between two levels the new piece is on its way
  final double level;
  final StreakColors colors;
  final double light;
  final double shown;

  // thinner lines and smaller stars around a large avatar
  final double weight;

  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _fill = Paint();

  double _has(int piece) => (level - piece + 1).clamp(0.0, 1.0);

  late final Color _lead = Color.lerp(colors.star, colors.gold, _has(9))!;

  void paintBehind() {
    _paintArms(_has(7));
    _paintDust(_has(1), _has(6));
    _paintOrbits(isFront: false);
  }

  void paintRing(double filled) {
    const rect = Rect.fromLTRB(
      -streakRing,
      -streakRing,
      streakRing,
      streakRing,
    );
    _line.strokeWidth = 2 * weight;
    canvas.drawOval(rect, _line..color = colors.track.withValues(alpha: shown));
    if (filled <= 0) return;
    canvas.drawArc(
      rect,
      -pi / 2,
      2 * pi * filled,
      false,
      _line..color = colors.star.withValues(alpha: shown),
    );
  }

  void paintAbove() {
    _paintOrbits(isFront: true);
    _flyer(_leadAt, 4, _lead, _has(1));
    _flyer(_secondAt, 3.1, colors.star, _has(2));
    _flyer(_thirdAt, 2.7, colors.gold, _has(8));
    _paintShot(_has(3));
  }

  Offset _leadAt(double t) =>
      Offset.fromDirection(t * 0.7 - 1, 26 + 1.8 * sin(t * 0.9));

  Offset _secondAt(double t) =>
      Offset.fromDirection(2 - t * 0.45, 28 + 1.2 * sin(t * 0.7 + 1));

  Offset _thirdAt(double t) =>
      Offset.fromDirection(4 + t * 0.55, 30 + 1.5 * sin(t * 0.8 + 2));

  void _flyer(
    Offset Function(double t) path,
    double size,
    Color color,
    double has,
  ) {
    if (has <= 0) return;
    _paintTail(path, color, has);
    _star(path(t), size * has * (1 + 0.15 * sin(t * 2.3 + size)), color, has);
  }

  void _paintTail(Offset Function(double t) path, Color color, double has) {
    if (has <= 0) return;
    _line.strokeWidth = 1.1 * weight;
    var from = path(t);
    for (var i = 1; i <= 10; i++) {
      final to = path(t - i * 0.075);
      _line.color = color.withValues(alpha: 0.5 * (1 - i / 11) * has * light);
      canvas.drawLine(from, to, _line);
      from = to;
    }
  }

  void _paintOrbits({required bool isFront}) {
    _orbit(-0.42 + t * 0.12, 1.1, _lead, _has(4), isFront);
    _orbit(0.72 - t * 0.09, -0.85, colors.star, _has(5), isFront);
  }

  // half of it lies behind the avatar, and the whole of it turns slowly
  void _orbit(double turn, double speed, Color color, double has, bool front) {
    if (has <= 0) return;
    final width = 28.5, height = 8.5 + 2.5 * sin(t * 0.35 + speed);
    canvas
      ..save()
      ..rotate(turn);
    _line
      ..strokeWidth = 0.8 * weight
      ..color = colors.star.withValues(
        alpha: (front ? 0.28 : 0.45) * has * light,
      );
    canvas.drawArc(
      Rect.fromLTRB(-width, -height, width, height),
      front ? 0 : pi,
      pi * has,
      false,
      _line,
    );
    final angle = t * speed;
    final at = Offset(cos(angle) * width, sin(angle) * height);
    if ((at.dy >= 0) == front) {
      _star(at, 3.3 * has * (1 + 0.2 * sin(angle)), color, has);
    }
    canvas.restore();
  }

  // a shooting star past the avatar, each time from another side
  void _paintShot(double has) {
    final passed = (t % _shotEvery) / _shotTime;
    if (has <= 0 || passed >= 1) return;
    final side = (t ~/ _shotEvery) * 2.4;
    final along = Offset.fromDirection(side);
    final off = Offset.fromDirection(side + pi / 2, 24);
    final shown = sin(passed * pi) * has * light;
    final head = -26 + 52 * Curves.easeInOut.transform(passed);
    _line.strokeWidth = 1.2 * weight;
    for (var i = 0; i < 8; i++) {
      _line.color = _lead.withValues(alpha: shown * (1 - i / 8) * 0.8);
      canvas.drawLine(
        off + along * (head - i * 1.6),
        off + along * (head - (i + 1) * 1.6),
        _line,
      );
    }
    _star(off + along * head, 2.6, _lead, sin(passed * pi) * has);
  }

  // a few specks from the first day, a whole cloud later
  void _paintDust(double few, double all) {
    for (var i = 0; i < _specks; i++) {
      final has = i < _firstSpecks ? few : all;
      if (has <= 0) return;
      final at = Offset.fromDirection(
        i * 2.4 + t * (0.1 + 0.02 * (i % 4)),
        23 + (i * 7) % 9,
      );
      final twinkle = 0.3 + 0.5 * sin(t * 1.3 + i * 1.7).abs();
      _dot(
        at,
        0.45 + 0.1 * (i % 4),
        i % 5 == 0 ? colors.gold : colors.star,
        (twinkle * has),
      );
    }
  }

  // two arms of a galaxy that turns behind the avatar
  void _paintArms(double has) {
    if (has <= 0) return;
    for (var i = 0; i < _armDots * 2; i++) {
      final k = (i ~/ 2) / _armDots;
      final at = Offset.fromDirection(
        i.isEven ? k * 1.9 + t * 0.25 : k * 1.9 + t * 0.25 + pi,
        21.5 + 10 * k,
      );
      _dot(at, 1.3 - k, colors.star, 0.6 * (1 - k * 0.8) * has);
    }
  }

  void _dot(Offset at, double radius, Color color, double alpha) {
    _fill.color = color.withValues(alpha: alpha * light);
    canvas.drawCircle(at, radius * sqrt(weight), _fill);
  }

  // thin rings of light over each other, softer towards the edge
  void _paintGlow(Color color, double light) {
    for (var i = 1; i <= _glowRings; i++) {
      final share = 2 * (1 - i / (_glowRings + 1)) / _glowRings;
      _fill.color = color.withValues(alpha: light * share);
      canvas.drawCircle(Offset.zero, _glowReach * i / _glowRings, _fill);
    }
  }

  // a glow, the star, and now and then a flash with long thin rays
  void _star(Offset at, double radius, Color color, double alpha) {
    final shown = alpha.clamp(0.0, 1.0) * light;
    if (shown <= 0) return;
    final beat = sin(t * 1.9 + radius * 7);
    // a bright heart would make a dark star look hollow
    final isDark = color.computeLuminance() < 0.3;
    final flash = pow(max(0, beat), 10).toDouble();
    final size = radius * sqrt(weight) * (1 + 0.35 * flash);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(size);
    _paintGlow(color, shown * (0.26 + 0.3 * flash));
    _fill.color = color.withValues(alpha: shown * (0.82 + 0.18 * beat));
    canvas
      ..drawPath(_starShape, _fill)
      ..save()
      ..scale(0.55);
    _fill.color = Color.lerp(
      color,
      colors.shine,
      (isDark ? 0.15 : 0.55) + 0.35 * flash,
    )!.withValues(alpha: shown);
    canvas
      ..drawPath(_starShape, _fill)
      ..restore();
    if (flash > 0.05) {
      _fill.color = color.withValues(alpha: shown * flash * 0.7);
      canvas
        ..scale(1.9, 0.3)
        ..drawPath(_starShape, _fill)
        ..scale(0.3 / 1.9, 1.9 / 0.3)
        ..drawPath(_starShape, _fill);
    }
    canvas.restore();
  }
}

const _glowReach = 2.3;
const _glowRings = 9;

// four points with sides that bend inwards
final _starShape = _bentStar();

Path _bentStar() => Path()
  ..moveTo(0, -1)
  ..quadraticBezierTo(0.13, -0.13, 1, 0)
  ..quadraticBezierTo(0.13, 0.13, 0, 1)
  ..quadraticBezierTo(-0.13, 0.13, -1, 0)
  ..quadraticBezierTo(-0.13, -0.13, 0, -1)
  ..close();
