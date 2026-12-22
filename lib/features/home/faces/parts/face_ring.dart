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
    this.child,
  });

  final double size;
  final double stroke;
  final Color track;
  final List<RingArc> arcs;

  // where the dot sits, null draws none
  final double? end;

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
    required this.mark,
  });

  final double stroke;
  final Color track;
  final List<RingArc> arcs;
  final double? end;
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
    canvas.drawCircle(spot, stroke * 0.3, Paint()..color = mark);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.stroke != stroke ||
      old.track != track ||
      old.end != end ||
      old.mark != mark ||
      !listEquals(old.arcs, arcs);
}
