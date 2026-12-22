import 'package:flutter/material.dart';

import '../../launch/liquid_mark.dart';
import 'tour_liquid.dart';

class TourPainter extends CustomPainter {
  TourPainter(this.liquid, this.scheme, this.logo) : super(repaint: liquid);

  final TourLiquid liquid;
  final ColorScheme scheme;
  final LiquidMark logo;
  final _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    final hole = liquid.hole();
    final outside = Path()..fillType = PathFillType.evenOdd;
    outside.addRect(full);
    if (hole != null) outside.addPath(hole, Offset.zero);
    final veil = Color.lerp(
      scheme.scrim,
      scheme.inverseSurface,
      0.10,
    )!.withValues(alpha: 0.62 * liquid.dim);
    canvas.drawPath(outside, _paint..color = veil);
    if (hole != null && liquid.fade < 1) {
      canvas.drawPath(
        hole,
        _paint..color = veil.withValues(alpha: veil.a * (1 - liquid.fade)),
      );
    }
    final accent = scheme.brightness == Brightness.dark
        ? scheme.primary
        : scheme.primaryContainer;
    if (liquid.hasDrop) {
      final rim = liquid.outer()..fillType = PathFillType.evenOdd;
      if (hole != null) rim.addPath(hole, Offset.zero);
      canvas.drawPath(
        rim,
        _paint..color = accent.withValues(alpha: liquid.fade * liquid.dim),
      );
    } else if (liquid.reduced && hole != null) {
      canvas.drawPath(
        hole,
        _paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = accent.withValues(alpha: liquid.fade * liquid.dim),
      );
      _paint.style = PaintingStyle.fill;
    }

    if (liquid.mark < 0.01) return;
    canvas.save();
    final center = full.center;
    canvas.translate(center.dx, center.dy);
    canvas.scale(markScale);
    _paint.color = accent.withValues(alpha: liquid.mark);
    logo.drawBody(canvas, _paint);
    if (liquid.wholeMark) {
      canvas.drawCircle(
        LiquidMark.releasedDot,
        LiquidMark.releasedRadius,
        _paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TourPainter oldDelegate) => oldDelegate.scheme != scheme;
}
