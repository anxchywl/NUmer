import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

const _dim = 0.5;
const _feather = 10.0;
const _glowDark = 0.08;
const _glowLight = 0.06;
const _ringWidth = 3.0;

// where the light is between two places: it glides, or one fades into the other
class HomeTourBeam {
  const HomeTourBeam(this.from, this.to, {this.fades = false});

  final RRect from;
  final RRect to;
  final bool fades;

  RRect at(double t) => fades ? to : RRect.lerp(from, to, t)!;
}

// dims the page and leaves a hole without an edge, the only soft shape in the app
class HomeTourLightPainter extends CustomPainter {
  HomeTourLightPainter({
    required this.beam,
    required this.progress,
    required this.scheme,
  }) : super(repaint: progress);

  final HomeTourBeam beam;
  final Animation<double> progress;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final screen = Offset.zero & size;
    canvas
      ..saveLayer(screen, Paint())
      ..drawRect(screen, Paint()..color = scheme.scrim.withValues(alpha: _dim));
    if (beam.fades && t < 1) _hole(canvas, beam.from, 1 - t);
    _hole(canvas, beam.at(t), beam.fades ? t : 1);
    canvas.restore();
    _glow(canvas, beam.at(t), beam.fades ? t : 1);
  }

  void _hole(Canvas canvas, RRect shape, double strength) => canvas.drawRRect(
    shape,
    Paint()
      ..blendMode = BlendMode.dstOut
      ..color = scheme.scrim.withValues(alpha: strength.clamp(0.0, 1.0))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _feather),
  );

  // a breath of light over the target, wider than it is tall
  void _glow(Canvas canvas, RRect shape, double strength) {
    final isDark = scheme.brightness == Brightness.dark;
    final color = isDark ? scheme.onSurface : scheme.surface;
    final box = shape.outerRect.inflate(12);
    if (box.isEmpty) return;
    final alpha = (isDark ? _glowDark : _glowLight) * strength.clamp(0.0, 1.0);
    final glow = ui.Gradient.radial(Offset.zero, 1, [
      color.withValues(alpha: alpha),
      color.withValues(alpha: 0),
    ]);
    canvas
      ..save()
      ..translate(box.center.dx, box.center.dy)
      ..scale(box.width / 2, box.height / 2)
      ..drawCircle(Offset.zero, 1, Paint()..shader = glow)
      ..restore();
  }

  @override
  bool shouldRepaint(HomeTourLightPainter old) =>
      old.beam != beam || old.scheme != scheme;
}

// closes around the tile while it is held, full when the tile comes up
class HomeTourRingPainter extends CustomPainter {
  HomeTourRingPainter({
    required this.shape,
    required this.held,
    required this.color,
  }) : super(repaint: held);

  final RRect shape;
  final Animation<double> held;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = held.value;
    if (t <= 0) return;
    final outline = _outline().computeMetrics().first;
    canvas.drawPath(
      outline.extractPath(0, outline.length * t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = _ringWidth
        ..color = color.withValues(alpha: min(1, t * 6)),
    );
  }

  // starts at the top left and runs clockwise
  Path _outline() {
    final box = shape.outerRect;
    final r = shape.tlRadiusX;
    final corner = Radius.circular(r);
    return Path()
      ..moveTo(box.left + r, box.top)
      ..lineTo(box.right - r, box.top)
      ..arcToPoint(Offset(box.right, box.top + r), radius: corner)
      ..lineTo(box.right, box.bottom - r)
      ..arcToPoint(Offset(box.right - r, box.bottom), radius: corner)
      ..lineTo(box.left + r, box.bottom)
      ..arcToPoint(Offset(box.left, box.bottom - r), radius: corner)
      ..lineTo(box.left, box.top + r)
      ..arcToPoint(Offset(box.left + r, box.top), radius: corner);
  }

  @override
  bool shouldRepaint(HomeTourRingPainter old) =>
      old.shape != shape || old.color != color;
}
