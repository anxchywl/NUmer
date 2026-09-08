import 'package:flutter/widgets.dart';

// one key of a move, x is in widths and y in heights of the figure
class SwapPose {
  const SwapPose(
    this.at, {
    this.x = 0,
    this.y = 0,
    this.turn = 0,
    this.width = 1,
    this.height = 1,
    this.opacity = 1,
    this.curve = Curves.ease,
  });

  final double at;
  final double x;
  final double y;

  // in degrees
  final double turn;
  final double width;
  final double height;
  final double opacity;

  // on the way to the next one
  final Curve curve;

  static SwapPose along(List<SwapPose> poses, double t) {
    if (t <= poses.first.at) return poses.first;
    if (t >= poses.last.at) return poses.last;
    final next = poses.indexWhere((pose) => pose.at > t);
    final (from, to) = (poses[next - 1], poses[next]);
    final part = from.curve.transform((t - from.at) / (to.at - from.at));
    double mix(double a, double b) => a + (b - a) * part;
    return SwapPose(
      t,
      x: mix(from.x, to.x),
      y: mix(from.y, to.y),
      turn: mix(from.turn, to.turn),
      width: mix(from.width, to.width),
      height: mix(from.height, to.height),
      opacity: mix(from.opacity, to.opacity),
    );
  }
}

// one way for a new character to take the place of the old one
class SwapWay {
  const SwapWay({
    required this.milliseconds,
    required this.comes,
    required this.leaves,
    this.isOldInFront = false,
    this.isWide = false,
  });

  final int milliseconds;
  final List<SwapPose> comes;
  final List<SwapPose> leaves;
  final bool isOldInFront;

  // they leave the circle at its sides too, not only above
  final bool isWide;
}

const _fall = Cubic(.5, 0, .9, .6);
const _fling = Cubic(.1, .6, .5, 1);

const swapWays = [
  // lands on the old one and flattens it
  SwapWay(
    milliseconds: 1000,
    comes: [
      SwapPose(0, y: -1.3, width: .94, height: 1.08, curve: _fall),
      SwapPose(.36, y: -.26, width: .94, height: 1.08, curve: Curves.linear),
      SwapPose(.43, width: 1.16, height: .8),
      SwapPose(.58, width: .95, height: 1.07),
      SwapPose(.74, width: 1.03, height: .97),
      SwapPose(.88),
    ],
    leaves: [
      SwapPose(.35),
      SwapPose(.43, width: 1.35, height: .08),
      SwapPose(.52, width: 1.5, height: .02, opacity: 0),
    ],
  ),
  // runs in and knocks it out
  SwapWay(
    milliseconds: 1000,
    isOldInFront: true,
    isWide: true,
    comes: [
      SwapPose(0, x: -1.25, y: -.14, turn: -26, curve: Cubic(.4, 0, .9, .7)),
      SwapPose(.32, x: -.46, y: -.12, turn: 14),
      SwapPose(.48, turn: 7, width: 1.07, height: .94),
      SwapPose(.64, turn: -4),
      SwapPose(.8, turn: 1.5),
      SwapPose(1),
    ],
    leaves: [
      SwapPose(.3),
      SwapPose(.36, x: .05, width: .82, height: 1.06, curve: _fling),
      SwapPose(.66, x: 1.9, y: -.62, turn: 210),
    ],
  ),
  // jumps out from below and throws it up
  SwapWay(
    milliseconds: 1050,
    comes: [
      SwapPose(.24, y: .95, curve: Cubic(.2, .7, .4, 1)),
      SwapPose(.48, y: -.14, width: .92, height: 1.1, curve: _fall),
      SwapPose(.66, width: 1.08, height: .89),
      SwapPose(.8, width: .97, height: 1.03),
      SwapPose(.92),
    ],
    leaves: [
      SwapPose(.2),
      SwapPose(.27, width: 1.07, height: .88, curve: Cubic(.15, .7, .5, 1)),
      SwapPose(.58, y: -1.65, turn: -28),
    ],
  ),
  // peeks in first, then pushes it aside
  SwapWay(
    milliseconds: 1250,
    isWide: true,
    comes: [
      SwapPose(0, x: 1.15, turn: -6),
      SwapPose(.18, x: .56, turn: -15),
      SwapPose(.34, x: .56, turn: -15),
      SwapPose(.45, x: .7, turn: 5, curve: Cubic(.6, 0, .9, .7)),
      SwapPose(.6, x: -.05, turn: -7, width: .95, height: 1.04),
      SwapPose(.76, x: .01, turn: 3),
      SwapPose(.9),
    ],
    leaves: [
      SwapPose(.16),
      SwapPose(.26, x: -.04, turn: -5),
      SwapPose(.46, x: -.04, turn: -5),
      SwapPose(.53, x: -.08, width: .8, height: 1.05, curve: _fling),
      SwapPose(.78, x: -1.4, y: .06, turn: -70),
    ],
  ),
  // lands on its head and presses it down
  SwapWay(
    milliseconds: 1200,
    isOldInFront: true,
    comes: [
      SwapPose(0, y: -1.35, curve: _fall),
      SwapPose(.24, y: -.5, width: 1.08, height: .9),
      SwapPose(.34, y: -.57, width: .97, height: 1.04),
      SwapPose(.42, y: -.52),
      SwapPose(.5, y: -.52, curve: Cubic(.5, 0, .8, .6)),
      SwapPose(.68, width: 1.09, height: .88),
      SwapPose(.82, width: .97, height: 1.03),
      SwapPose(.94),
    ],
    leaves: [
      SwapPose(.22),
      SwapPose(.28, width: 1.12, height: .84),
      SwapPose(.38, height: .96),
      SwapPose(.5, width: 1.04, height: .92, curve: Cubic(.5, 0, .8, .6)),
      SwapPose(.67, y: .9, width: 1.15, height: .7),
    ],
  ),
];
