import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../launch/liquid_mark.dart';
import '../stage/sample_state.dart';
import 'tour_liquid.dart';

// moves on a layer of its own, so the words and the screen are not painted again
class TourVeil extends StatelessWidget {
  const TourVeil(this.liquid, this.logo, this.state, {super.key});

  final TourLiquid liquid;
  final LiquidMark logo;
  final TourState state;

  // the drop takes the colour that is tried in the settings
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ListenableBuilder(
      listenable: state,
      builder: (context, _) => CustomPaint(
        painter: TourPainter(
          liquid,
          NumerTheme.build(
            seed: state.accentColor,
            brightness: Theme.of(context).brightness,
          ).colorScheme,
          logo,
        ),
      ),
    ),
  );
}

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
      final tip = liquid.tip;
      canvas.save();
      if (tip != null) {
        _paintRing(canvas, tip, scheme.primary);
        canvas.translate(tip.dx, tip.dy);
        canvas.scale(1 - 0.16 * liquid.press);
        canvas.translate(-tip.dx, -tip.dy);
      }
      // the lighter screen under a cursor does not make the cursor pale
      final body = liquid.dim + (1 - liquid.dim) * liquid.cursor;
      if (liquid.cursor > 0.01) {
        canvas.drawPath(
          rim,
          _paint
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 5 * liquid.cursor
            ..color = scheme.surface.withValues(alpha: liquid.cursor),
        );
        _paint.style = PaintingStyle.fill;
      }
      final shade = Color.lerp(accent, scheme.primary, liquid.cursor)!;
      canvas.drawPath(
        rim,
        _paint..color = shade.withValues(alpha: liquid.fade * body),
      );
      canvas.restore();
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

  void _paintRing(Canvas canvas, Offset tip, Color accent) {
    if (liquid.ring > 0.98) return;
    canvas.drawCircle(
      tip,
      8 + 26 * liquid.ring,
      _paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = accent.withValues(alpha: (1 - liquid.ring) * liquid.fade),
    );
    _paint.style = PaintingStyle.fill;
  }

  @override
  bool shouldRepaint(TourPainter oldDelegate) => oldDelegate.scheme != scheme;
}
