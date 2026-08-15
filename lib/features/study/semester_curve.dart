import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

// a smooth line through the points, level at each of them
class SemesterCurve {
  const SemesterCurve(this.points, this.level);

  // from left to right
  final List<Offset> points;

  // the height without any point
  final double level;

  Path get path {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final (from, to) = (points[i - 1], points[i]);
      final middle = (from.dx + to.dx) / 2;
      path.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
    }
    return path;
  }

  // beyond both ends the line goes on level
  double heightAt(double x) {
    if (points.isEmpty) return level;
    if (x <= points.first.dx) return points.first.dy;
    if (x >= points.last.dx) return points.last.dy;
    final next = points.indexWhere((point) => point.dx >= x);
    final (from, to) = (points[next - 1], points[next]);
    final across = (x - from.dx) / (to.dx - from.dx);
    var (low, high) = (0.0, 1.0);
    for (var i = 0; i < 20; i++) {
      final t = (low + high) / 2;
      final reached = 1.5 * t * (1 - t) + t * t * t;
      if (reached < across) {
        low = t;
      } else {
        high = t;
      }
    }
    final t = (low + high) / 2;
    return lerpDouble(from.dy, to.dy, t * t * (3 - 2 * t))!;
  }
}

class SemesterCurvePainter extends CustomPainter {
  SemesterCurvePainter({
    required this.curve,
    required this.drawn,
    required this.color,
  }) : super(repaint: drawn);

  final SemesterCurve curve;
  final Animation<double> drawn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (curve.points.length < 2) return;
    final metric = curve.path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * drawn.value.clamp(0, 1)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(SemesterCurvePainter oldDelegate) =>
      oldDelegate.color != color ||
      !listEquals(oldDelegate.curve.points, curve.points);
}
