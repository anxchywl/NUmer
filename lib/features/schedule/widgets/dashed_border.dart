import 'package:flutter/rendering.dart';

const _dash = 4.0;
const _pause = 3.0;

class DashedBorder extends CustomPainter {
  const DashedBorder(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final line in edge.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += _dash + _pause) {
        canvas.drawPath(line.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorder old) =>
      old.color != color || old.radius != radius;
}
