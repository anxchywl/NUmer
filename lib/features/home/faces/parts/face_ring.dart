import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// start and sweep are parts of the whole circle, from the top clockwise
@immutable
class RingArc {
  const RingArc(this.start, this.sweep, this.color);

  final double start;
  final double sweep;
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is RingArc &&
      other.start == start &&
      other.sweep == sweep &&
      other.color == color;

  @override
  int get hashCode => Object.hash(start, sweep, color);
}

class FaceRing extends StatelessWidget {
  const FaceRing({
    super.key,
    required this.size,
    required this.stroke,
    required this.track,
    required this.arcs,
    this.end,
    this.isDone = false,
    this.child,
  });

  final double size;
  final double stroke;
  final Color track;
  final List<RingArc> arcs;

  // where the dot sits, null draws none
  final double? end;

  // a check in place of the dot
  final bool isDone;
  final Widget? child;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(size),
      painter: _RingPainter(
        stroke: stroke,
        track: track,
        arcs: arcs,
        end: end,
        isDone: isDone,
        mark: Theme.of(context).colorScheme.surface,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.stroke,
    required this.track,
    required this.arcs,
    required this.end,
    required this.isDone,
    required this.mark,
  });

  final double stroke;
  final Color track;
  final List<RingArc> arcs;
  final double? end;
  final bool isDone;
  final Color mark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final circle = Rect.fromCircle(center: center, radius: radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, line..color = track);
    line.strokeCap = StrokeCap.round;
    for (final arc in arcs) {
      canvas.drawArc(
        circle,
        (arc.start - 0.25) * 2 * math.pi,
        math.max(arc.sweep, 0.0001) * 2 * math.pi,
        false,
        line..color = arc.color,
      );
    }
    _paintEnd(canvas, center, radius);
  }

  void _paintEnd(Canvas canvas, Offset center, double radius) {
    final at = end;
    if (at == null) return;
    final angle = (at - 0.25) * 2 * math.pi;
    final spot = center + Offset.fromDirection(angle, radius);
    if (!isDone) {
      canvas.drawCircle(spot, stroke * 0.3, Paint()..color = mark);
      return;
    }
    final unit = stroke / 10;
    final check = Path()
      ..moveTo(spot.dx - 3.4 * unit, spot.dy + 0.2 * unit)
      ..relativeLineTo(2.2 * unit, 2.2 * unit)
      ..relativeLineTo(4.6 * unit, -4.6 * unit);
    canvas.drawPath(
      check,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * unit
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = mark,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.stroke != stroke ||
      old.track != track ||
      old.end != end ||
      old.isDone != isDone ||
      old.mark != mark ||
      !listEquals(old.arcs, arcs);
}
