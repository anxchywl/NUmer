import 'dart:math';

import 'package:flutter/widgets.dart';

const homeTourLight = 18.0;
const homeTourRing = 8.0;
const homeTourBubbleWidth = 340.0;
const _minBubbleWidth = 240.0;
const _gap = 12.0;
const _side = 16.0;

enum HomeTourSide { below, above, beside, docked }

// the screen without its system bars, and where the tab bar begins
@immutable
class HomeTourScreen {
  const HomeTourScreen({
    required this.size,
    required this.safe,
    required this.barTop,
  });

  final Size size;
  final EdgeInsets safe;
  final double barTop;

  double get left => safe.left + _side;
  double get right => size.width - safe.right - _side;
  double get bubbleWidth => min(homeTourBubbleWidth, right - left);
}

@immutable
class HomeTourSpot {
  const HomeTourSpot({
    required this.light,
    required this.ring,
    required this.target,
    required this.bubble,
    required this.side,
    this.textLimit = double.infinity,
  });

  final RRect light;
  final RRect ring;
  final Rect target;
  final Rect bubble;
  final HomeTourSide side;

  // how far the text may grow with the system setting
  final double textLimit;

  HomeTourSpot withTextLimit(double limit) => HomeTourSpot(
    light: light,
    ring: ring,
    target: target,
    bubble: bubble,
    side: side,
    textLimit: limit,
  );

  @override
  bool operator ==(Object other) =>
      other is HomeTourSpot &&
      other.light == light &&
      other.target == target &&
      other.bubble == bubble &&
      other.side == side &&
      other.textLimit == textLimit;

  @override
  int get hashCode => Object.hash(light, target, bubble, side, textLimit);
}

typedef BubbleHeight = double Function(double width);

RRect homeTourOutline(Rect target, double? radius, double pad) {
  final box = target.inflate(pad);
  final round = radius == null ? box.shortestSide / 2 : radius + pad;
  return RRect.fromRectAndRadius(box, Radius.circular(round));
}

// the first target that leaves the bubble a place of its own, best one first
HomeTourSpot placeHomeTour({
  required List<Rect> targets,
  required double? radius,
  required HomeTourScreen screen,
  required BubbleHeight heightOf,
}) {
  for (final overBar in [false, true]) {
    for (final target in targets) {
      final hole = target.inflate(homeTourLight);
      final placed = _beside(hole, screen, heightOf, overBar: overBar);
      if (placed == null) continue;
      return _spot(target, radius, placed.$1, placed.$2);
    }
  }
  final width = screen.bubbleWidth;
  final height = heightOf(width);
  final top = screen.size.height - screen.safe.bottom - _gap - height;
  final docked = Rect.fromLTWH(
    (screen.left + screen.right - width) / 2,
    max(screen.safe.top, top),
    width,
    height,
  );
  return _spot(targets.last, radius, docked, HomeTourSide.docked);
}

HomeTourSpot _spot(
  Rect target,
  double? radius,
  Rect bubble,
  HomeTourSide side,
) => HomeTourSpot(
  light: homeTourOutline(target, radius, homeTourLight),
  ring: homeTourOutline(target, radius, homeTourRing),
  target: target,
  bubble: bubble,
  side: side,
);

(Rect, HomeTourSide)? _beside(
  Rect hole,
  HomeTourScreen screen,
  BubbleHeight heightOf, {
  required bool overBar,
}) {
  final width = screen.bubbleWidth;
  final height = heightOf(width);
  final bottom = overBar
      ? screen.size.height - screen.safe.bottom - _gap / 2
      : screen.barTop - _gap;
  final left = (hole.center.dx - width / 2).clamp(
    screen.left,
    screen.right - width,
  );
  final below = Rect.fromLTWH(left, hole.bottom + _gap, width, height);
  if (below.bottom <= bottom) return (below, HomeTourSide.below);
  final above = Rect.fromLTWH(left, hole.top - _gap - height, width, height);
  if (above.top >= screen.safe.top) return (above, HomeTourSide.above);

  final toRight = screen.right - hole.right - _gap;
  final toLeft = hole.left - _gap - screen.left;
  final free = min(max(toRight, toLeft), homeTourBubbleWidth);
  if (free < _minBubbleWidth) return null;
  final tall = heightOf(free);
  if (screen.safe.top + tall > bottom) return null;
  final top = (hole.center.dy - tall / 2).clamp(screen.safe.top, bottom - tall);
  final x = toRight >= toLeft ? hole.right + _gap : hole.left - _gap - free;
  return (Rect.fromLTWH(x, top, free, tall), HomeTourSide.beside);
}
