import 'dart:math' as math;

import 'package:flutter/material.dart';

// the hue of the accent they were taken in
const _takenIn = 218.0;
const _grey = 0.08;

// turns the pictures to the accent of the account, greys stay grey
ColorFilter campusLookTint(Color accent) {
  final to = HSLColor.fromColor(accent);
  final turn = (to.hue - _takenIn) * math.pi / 180;
  final strength = to.saturation < _grey ? 0.0 : 1.0;
  final c = math.cos(turn) * strength;
  final s = math.sin(turn) * strength;
  const r = 0.213;
  const g = 0.715;
  const b = 0.072;
  return ColorFilter.matrix([
    ...[r + c * (1 - r) - s * r, g - c * g - s * g, b - c * b + s * (1 - b)],
    ...[0, 0],
    ...[
      r - c * r + s * 0.143,
      g + c * (1 - g) + s * 0.140,
      b - c * b - s * 0.283,
    ],
    ...[0, 0],
    ...[r - c * r - s * (1 - r), g - c * g + s * g, b + c * (1 - b) + s * b],
    ...[0, 0],
    ...[0, 0, 0, 1, 0],
  ]);
}
