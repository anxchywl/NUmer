import 'dart:math';

import 'package:flutter/rendering.dart';

// the drawing uses the 24 unit canvas of the design
const double _canvas = 24;
const double _stroke = 2;

const _burstDistances = [14.0, 12.0, 16.0, 15.0, 16.0, 12.0, 14.0];
const _burstSpread = 80.0;
const _burstStart = 0.25;

// where the fingertip is, from the middle of the button
const _fingertip = Offset(-1.1, -6.7);

class NudgePainter extends CustomPainter {
  const NudgePainter({
    required this.poke,
    required this.burst,
    required this.color,
    required this.accent,
    required this.quiet,
    required this.inkOpacity,
    required this.showRays,
    this.drawn = 22,
  });

  // 0 at rest, 1 at the top of a poke
  final double poke;

  // 0 before and after the particles fly
  final double burst;
  final Color color;
  final Color accent;
  final Color quiet;
  final double inkOpacity;
  final bool showRays;
  final double drawn;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    _paintFinger(canvas, center);
    if (burst > _burstStart && burst < 1) {
      _paintBurst(canvas, center + _fingertip);
    }
  }

  void _paintFinger(Canvas canvas, Offset center) {
    final scale = drawn / _canvas;
    final ink = Paint()
      ..color = color.withValues(alpha: inkOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..translate(center.dx - drawn / 2, center.dy - drawn / 2 - 1.5 * poke)
      ..scale(scale)
      ..drawPath(_hand, ink);
    if (showRays) {
      final away = poke;
      canvas
        ..drawLine(
          Offset(7.6 - away, 3.2 - away),
          Offset(6.4 - away, 2 - away),
          ink,
        )
        ..drawLine(
          Offset(14 + away, 3.2 - away),
          Offset(15.2 + away, 2 - away),
          ink,
        );
    }
    canvas.restore();
  }

  void _paintBurst(Canvas canvas, Offset from) {
    final t = (burst - _burstStart) / (1 - _burstStart);
    final flown = 1 - pow(1 - t, 3).toDouble();
    for (final (i, distance) in _burstDistances.indexed) {
      final angle = (i / 3 - 1) * _burstSpread * pi / 180;
      final isDash = i == 1 || i == 5;
      final size = isDash ? const Size(2.5, 6) : const Size.square(3);
      final paint = Paint()
        ..color = (i == 3 ? accent : quiet).withValues(alpha: 1 - t);
      canvas
        ..save()
        ..translate(
          from.dx + sin(angle) * distance * flown,
          from.dy - cos(angle) * distance * flown,
        )
        ..rotate(isDash ? angle : 0)
        ..scale(1 - 0.8 * flown)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: size.width,
              height: size.height,
            ),
            Radius.circular(size.width / 2),
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(NudgePainter old) =>
      old.poke != poke ||
      old.burst != burst ||
      old.color != color ||
      old.accent != accent ||
      old.quiet != quiet ||
      old.inkOpacity != inkOpacity ||
      old.showRays != showRays ||
      old.drawn != drawn;
}

final Path _hand = _buildHand();

Path _buildHand() {
  final path = Path()
    ..moveTo(9, 12.5)
    ..lineTo(9, 5.25);
  void arc(double dx, double dy, double radius) =>
      path.relativeArcToPoint(Offset(dx, dy), radius: Radius.circular(radius));
  arc(3.5, 0, 1.75);
  path.lineTo(12.5, 10.5);
  arc(3, 0, 1.5);
  arc(3, 0.5, 1.5);
  path.lineTo(18.5, 16);
  arc(-4.5, 4.5, 4.5);
  path.lineTo(12, 20.5);
  arc(-3.6, -1.8, 4.5);
  path.lineTo(5.6, 15.2);
  arc(2.2, -1.7, 1.4);
  path
    ..lineTo(9, 15)
    ..close();
  return path.shift(const Offset(0, 1.6));
}
