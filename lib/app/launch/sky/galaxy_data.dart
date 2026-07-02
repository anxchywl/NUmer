import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:numer_app/app/launch/sky/sky_math.dart';
import 'package:numer_app/app/launch/sky/sky_palette.dart';

const galaxyStars = 9000;
const gasSize = 160;

// half the width of the gas picture, in artboard points
const gasReach = 215.0;

const _coreShare = 0.16;
const _armShare = 0.7;
const _warmShare = 0.045;

// the whole disc at rest, a frame only turns and projects it
class GalaxyData {
  GalaxyData(int count)
    : x = Float32List(count),
      y = Float32List(count),
      height = Float32List(count),
      size = Float32List(count),
      light = Float32List(count),
      colour = Uint8List(count),
      gas = Uint8List(gasSize * gasSize * 4);

  final Float32List x;
  final Float32List y;
  final Float32List height;
  final Float32List size;
  final Float32List light;
  final Uint8List colour;
  final Uint8List gas;

  int get count => x.length;
}

// 10 ms on a laptop and several times that on a phone, too long for the ui thread
Future<GalaxyData> loadGalaxy() => compute(buildGalaxy, galaxyStars);

GalaxyData buildGalaxy(int count) {
  final data = GalaxyData(count);
  // the same numbers every run, so each launch looks the same
  final random = Random(11);
  for (var i = 0; i < count; i++) {
    _placeStar(data, i, random);
  }
  _paintGas(data.gas);
  return data;
}

double _normal(Random random) =>
    sqrt(-2 * log(1 - random.nextDouble() * 0.9999)) *
    cos(2 * pi * random.nextDouble());

void _placeStar(GalaxyData data, int i, Random random) {
  final isCore = random.nextDouble() < _coreShare;
  final radius = isCore
      ? 1 + _normal(random).abs() * 15
      : 12 + pow(random.nextDouble(), 0.8) * 165.0;
  final isArm = !isCore && random.nextDouble() < _armShare;
  final double angle;
  if (isArm) {
    final spread = 0.34 * exp(-radius / 150) + 0.1;
    final side = random.nextBool() ? 0 : pi;
    angle = side + _normal(random) * spread - armPhase(radius);
    data.x[i] = cos(angle) * radius;
    data.y[i] = sin(angle) * radius;
  } else {
    // ovals that turn with the radius crowd into arms by themselves
    angle = random.nextDouble() * 2 * pi;
    final x = cos(angle) * radius;
    final y = sin(angle) * radius * 0.74;
    final turn = 1.35 - armPhase(radius);
    data.x[i] = x * cos(turn) - y * sin(turn);
    data.y[i] = x * sin(turn) + y * cos(turn);
  }
  final flat = isCore ? 7 * exp(-radius / 30) + 1.5 : 2.6;
  data.height[i] = _normal(random) * flat;
  final isBig = random.nextDouble() > 0.996;
  data.size[i] = isBig
      ? 1.6 + random.nextDouble() * 0.8
      : 0.42 + pow(random.nextDouble(), 4) * 0.85;
  data.light[i] = 0.5 + random.nextDouble() * 0.5;
  data.colour[i] = _colourAt(radius, random);
}

int _colourAt(double radius, Random random) {
  if (radius > 30 && random.nextDouble() < _warmShare) return warmColour;
  final k = 0.5 * smooth(6, 42, radius) + 0.5 * smooth(60, 175, radius);
  return (k * (colourSteps - 1)).round();
}

void _paintGas(Uint8List pixels) {
  for (var row = 0; row < gasSize; row++) {
    for (var column = 0; column < gasSize; column++) {
      final x = ((column + 0.5) / gasSize * 2 - 1) * gasReach;
      final y = ((row + 0.5) / gasSize * 2 - 1) * gasReach;
      final alpha = (_gasAt(x, y).clamp(0.0, 1.0) * 255).round();
      final at = (row * gasSize + column) * 4;
      pixels.fillRange(at, at + 4, alpha);
    }
  }
}

double _gasAt(double x, double y) {
  final radius = sqrt(x * x + y * y);
  if (radius >= gasReach) return 0;
  final phase = 2 * (atan2(y, x) + armPhase(radius));
  final arm = 0.5 + 0.5 * cos(phase);
  final cloud = _clouds(x * 0.034 + 4, y * 0.034 + 4);
  final fine = _clouds(x * 0.1 + cloud * 2.6 + 9, y * 0.1 + cloud * 2.6 + 9);
  final disc = exp(-radius / 70) * (1 - smooth(120, gasReach, radius));
  final gas =
      disc *
      (0.16 + 1.25 * pow(arm, 2.2)) *
      smooth(0.18, 0.85, cloud * 0.65 + fine * 0.5);
  // dust lanes on the inner edge of the arms
  final lane =
      pow(0.5 + 0.5 * cos(phase + 1.25), 9) *
      smooth(12, 34, radius) *
      (1 - smooth(70, 170, radius));
  return gas * (1 - 0.6 * lane * smooth(0.3, 0.7, fine));
}

double _clouds(double x, double y) {
  var sum = 0.0;
  var weight = 0.5;
  for (var i = 0; i < 4; i++) {
    sum += weight * _noise(x, y);
    final next = 1.6 * x - 1.2 * y;
    y = 1.2 * x + 1.6 * y;
    x = next;
    weight /= 2;
  }
  return sum;
}

double _noise(double x, double y) {
  final column = x.floorToDouble();
  final row = y.floorToDouble();
  final u = smooth(0, 1, x - column);
  final v = smooth(0, 1, y - row);
  return lerp(
    lerp(_hash(column, row), _hash(column + 1, row), u),
    lerp(_hash(column, row + 1), _hash(column + 1, row + 1), u),
    v,
  );
}

double _hash(double x, double y) {
  var a = _fraction(x * 123.34);
  var b = _fraction(y * 456.21);
  final d = a * (a + 45.32) + b * (b + 45.32);
  a += d;
  b += d;
  return _fraction(a * b);
}

double _fraction(double v) => v - v.floorToDouble();
