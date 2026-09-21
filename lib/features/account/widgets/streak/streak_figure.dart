import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'streak_level.dart';
import 'streak_sky.dart';

const _base = 32.0;
const _smallest = 0.8;

// what is still ahead today is drawn quieter
const _quiet = 0.6;

// the ring, its stars and the count, laid out as large as the avatar alone
class StreakFigure extends StatelessWidget {
  const StreakFigure({
    super.key,
    required this.size,
    required this.seconds,
    required this.level,
    required this.filled,
    this.shown = 1,
    this.bounce = 1,
    this.badge,
    this.badgeScale = 1,
    this.ripple = 0,
    this.child,
  });

  final double size;
  final ValueListenable<double> seconds;
  final double level;

  // how much of the ring is coloured, from 0 to 1
  final double filled;
  final double shown;
  final double bounce;
  final Widget? badge;
  final double badgeScale;

  // a circle that runs outwards when the stars land
  final double ripple;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = StreakColors.of(context);
    Widget sky({required bool isFront}) => Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _SkyPainter(
              seconds: seconds,
              colors: colors,
              level: level,
              filled: filled,
              shown: shown,
              bounce: bounce,
              ripple: ripple,
              isFront: isFront,
            ),
          ),
        ),
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (shown > 0) sky(isFront: false),
          ?child,
          if (shown > 0) sky(isFront: true),
          if (shown > 0 && badge != null) _placedBadge(badge!),
        ],
      ),
    );
  }

  // in the middle of the ring's foot, a long count may be wider than the avatar
  Widget _placedBadge(Widget badge) => Positioned(
    left: -_base,
    right: -_base,
    top: 0,
    bottom: 0,
    child: IgnorePointer(
      child: Center(
        child: Transform.translate(
          offset: Offset(0, streakRing * size / _base),
          child: Transform.scale(
            scale: badgeScale * shown * bounce * (1 + (size / _base - 1) * 0.3),
            child: badge,
          ),
        ),
      ),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({
    required this.seconds,
    required this.colors,
    required this.level,
    required this.filled,
    required this.shown,
    required this.bounce,
    required this.ripple,
    required this.isFront,
  }) : super(repaint: seconds);

  final ValueListenable<double> seconds;
  final StreakColors colors;
  final double level;
  final double filled;
  final double shown;
  final double bounce;
  final double ripple;
  final bool isFront;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _base;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale * (_smallest + (1 - _smallest) * shown) * bounce);
    final sky = StreakSky(
      canvas: canvas,
      t: seconds.value,
      level: level,
      colors: colors,
      light: _quiet + (1 - _quiet) * filled,
      shown: shown,
      weight: (1 + (scale - 1) * 0.35) / scale,
    );
    if (isFront) {
      sky
        ..paintRing(filled)
        ..paintAbove();
      _paintRipple(canvas);
    } else {
      sky.paintBehind();
    }
    canvas.restore();
  }

  void _paintRipple(Canvas canvas) {
    if (ripple <= 0 || ripple >= 1) return;
    canvas.drawCircle(
      Offset.zero,
      streakRing + 15 * Curves.easeOutCubic.transform(ripple),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = colors.star.withValues(alpha: 0.35 * (1 - ripple)),
    );
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.seconds != seconds ||
      old.colors != colors ||
      old.level != level ||
      old.filled != filled ||
      old.shown != shown ||
      old.bounce != bounce ||
      old.ripple != ripple;
}

double streakLevelAt(int count) => streakLevelOf(count).toDouble();
