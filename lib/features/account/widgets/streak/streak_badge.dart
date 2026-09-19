import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'streak_sky.dart';

const _edge = 2.0;
const _maxTextScale = 1.3;

// how far each feather reaches and how steep it stands
const _feathers = [(13.0, -0.12), (15.5, -0.52), (16.5, -0.92)];

// the count of the streak on a badge that gets richer with the level
class StreakBadge extends StatelessWidget {
  const StreakBadge({
    super.key,
    required this.count,
    required this.level,
    required this.filled,
    this.before = 0,
    this.turned = 1,
  });

  final int count;

  // between two levels the new piece is on its way
  final double level;
  final double filled;

  // the number it turns over from, and how far it has turned
  final int before;
  final double turned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = StreakColors.of(context);
    final isGold = (level - 8).clamp(0.0, 1.0);
    final ink = Color.lerp(
      scheme.onSurfaceVariant,
      Color.lerp(
        scheme.onPrimary,
        Color.lerp(colors.gold, colors.shade, 0.75),
        isGold,
      ),
      filled,
    );
    final style = context.text.micro.copyWith(color: ink);
    return ExcludeSemantics(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: _maxTextScale,
        child: CustomPaint(
          painter: _BadgePainter(
            level: level,
            filled: filled,
            colors: colors,
            page: scheme.surface,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: turned < 1
                ? _turning(style)
                : Text('$count', maxLines: 1, style: style),
          ),
        ),
      ),
    );
  }

  // one number rolls out as the next one rolls in
  Widget _turning(TextStyle style) {
    Widget roll(int number, double shift, double shown) =>
        FractionalTranslation(
          translation: Offset(0, shift),
          child: FadeTransition(
            opacity: AlwaysStoppedAnimation(shown),
            child: Text('$number', maxLines: 1, style: style),
          ),
        );
    return ClipRect(
      child: Stack(
        alignment: Alignment.center,
        children: [
          roll(count, 1 - turned, turned),
          if (before > 0) roll(before, -turned, 1 - turned),
        ],
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  _BadgePainter({
    required this.level,
    required this.filled,
    required this.colors,
    required this.page,
  });

  final double level;
  final double filled;
  final StreakColors colors;
  final Color page;

  double _has(int piece) => (level - piece + 1).clamp(0.0, 1.0);

  // everything is pale until today has study
  Color _lit(Color color) => Color.lerp(colors.track, color, filled)!;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);
    final body = _body(size);
    final metal = Color.lerp(colors.star, colors.gold, _has(9))!;
    final trim = Color.lerp(
      Color.lerp(metal, colors.shine, 0.5),
      colors.gold,
      _has(7) * (1 - _has(9)),
    )!;
    // the steepest feather lies at the back
    for (var i = _feathers.length - 1; i >= 0; i--) {
      final has = _has(const [4, 6, 8][i]);
      if (has <= 0) continue;
      final color = i == 1
          ? Color.lerp(metal, trim, max(0.5, _has(7)))!
          : Color.lerp(metal, colors.shine, 0.12 + i * 0.12)!;
      _piece(canvas, _wings(size.width / 2, i, has), _lit(color));
    }
    _paintBody(canvas, size, body, metal);
    _paintRim(canvas, size, trim);
    _paintGem(canvas, size, trim);
    canvas.restore();
  }

  // a line of the page keeps every piece apart from what lies below
  void _piece(Canvas canvas, Path path, Color color) => canvas
    ..drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = _edge
        ..color = page,
    )
    ..drawPath(path, Paint()..color = color);

  // a pill whose ends grow into points
  Path _body(Size size, [double inset = 0]) {
    final w = size.width / 2 - inset, h = size.height / 2 - inset;
    final sharp = _has(2);
    final point = w + 3 * sharp - inset * 0.4;
    final round = h * (1 - sharp);
    return Path()
      ..moveTo(-w + round, -h)
      ..lineTo(w - round, -h)
      ..quadraticBezierTo(w, -h, point, 0)
      ..quadraticBezierTo(w, h, w - round, h)
      ..lineTo(-w + round, h)
      ..quadraticBezierTo(-w, h, -point, 0)
      ..quadraticBezierTo(-w, -h, -w + round, -h)
      ..close();
  }

  void _paintBody(Canvas canvas, Size size, Path body, Color metal) {
    final depth = _has(4) * filled;
    canvas
      ..drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = _edge * 2
          ..color = page,
      )
      ..drawPath(
        body,
        Paint()..color = Color.lerp(_lit(metal), colors.shine, 0.14 * depth)!,
      );
    if (depth <= 0) return;
    // the lower half lies in the shade
    canvas
      ..save()
      ..clipPath(body)
      ..drawRect(
        Rect.fromLTRB(-size.width, 0, size.width, size.height),
        Paint()..color = colors.shade.withValues(alpha: 0.12 * depth),
      )
      ..restore();
  }

  void _paintRim(Canvas canvas, Size size, Color trim) {
    final has = _has(3);
    if (has <= 0) return;
    canvas.drawPath(
      _body(size, 0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1
        ..color = Color.lerp(
          _lit(trim),
          colors.shade,
          0.1 * (1 - filled),
        )!.withValues(alpha: has),
    );
  }

  Path _wings(double w, int index, double has) {
    final (reach, steep) = _feathers[index];
    final root = Offset(w - 1.5, 1.5 - index);
    final tip = root + Offset.fromDirection(steep, (reach + 2) * has);
    final side = Offset.fromDirection(steep + pi / 2, 3.4);
    final bend = Offset.lerp(root, tip, 0.6)! + side * 1.25;
    final right = Path()
      ..moveTo(root.dx - side.dx, root.dy - side.dy)
      ..lineTo(tip.dx, tip.dy)
      ..quadraticBezierTo(
        bend.dx,
        bend.dy,
        root.dx + side.dx,
        root.dy + side.dy,
      )
      ..close();
    return Path()
      ..addPath(right, Offset.zero)
      ..addPath(
        right,
        Offset.zero,
        matrix4: Matrix4.diagonal3Values(-1, 1, 1).storage,
      );
  }

  void _paintGem(Canvas canvas, Size size, Color trim) {
    final has = _has(5);
    if (has <= 0) return;
    final foot = size.height / 2 + 1.4;
    final w = 3 * has, h = 2.6 * has;
    final gem = Path()
      ..addPolygon([
        Offset(0, foot - h),
        Offset(w, foot),
        Offset(0, foot + h),
        Offset(-w, foot),
      ], true);
    _piece(canvas, gem, _lit(trim));
    canvas.drawPath(
      Path()..addPolygon([
        Offset(0, foot - h),
        Offset(w, foot),
        Offset(-w, foot),
      ], true),
      Paint()..color = colors.shine.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.level != level ||
      old.filled != filled ||
      old.colors != colors ||
      old.page != page;
}
