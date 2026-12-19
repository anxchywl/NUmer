import 'dart:math';

import 'package:flutter/painting.dart';

// spread over the whole palette, the first is the icon the app is installed with.
// scripts/make_app_icons.py draws one icon for each, a phone can wear any of them,
// so none may ever be removed
const iconColors = [
  0xFF2F46FF,
  0xFF448AFF,
  0xFF06B6D4,
  0xFF10B981,
  0xFF84CC16,
  0xFFFACC15,
  0xFFF97316,
  0xFFFF7F50,
  0xFFF43F5E,
  0xFFEC4899,
  0xFFD946EF,
  0xFF7C3AED,
  0xFF795548,
  0xFF0E0F14,
  0xFF3E3E46,
  0xFF8E8E96,
  0xFFC9C9D1,
  0xFFF4F4F6,
  0xFFE62E2E,
  0xFFE65C2E,
  0xFFE68A2E,
  0xFFE6B82E,
  0xFFE6E62E,
  0xFFB8E62E,
  0xFF8AE62E,
  0xFF2EE62E,
  0xFF2EE68A,
  0xFF2EE6B8,
  0xFF2EE6E6,
  0xFF2E8AE6,
  0xFF2E5CE6,
  0xFF5C2EE6,
  0xFFB82EE6,
  0xFFE62EB8,
  0xFFED8282,
  0xFFEDA682,
  0xFFEDCA82,
  0xFFEDED82,
  0xFFCAED82,
  0xFFA6ED82,
  0xFF82EDA6,
  0xFF82EDCA,
  0xFF82EDED,
  0xFF82CAED,
  0xFF82A6ED,
  0xFF8282ED,
  0xFFA682ED,
  0xFFCA82ED,
  0xFFED82ED,
  0xFFED82CA,
  0xFFED82A6,
  0xFF801313,
  0xFF803713,
  0xFF805B13,
  0xFF808013,
  0xFF5B8013,
  0xFF138013,
  0xFF13805B,
  0xFF138080,
  0xFF135B80,
  0xFF133780,
  0xFF131380,
  0xFF371380,
  0xFF5B1380,
  0xFF801380,
  0xFF80135B,
  0xFF801337,
  0xFF9E5757,
  0xFF9E9E57,
  0xFF579E57,
  0xFF579E9E,
  0xFF57579E,
  0xFF9E579E,
];

String iconNameOf(int color) =>
    'icon_${(color & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

int nearestIconColor(Color color) {
  final wanted = _perceived(color);
  var (best, least) = (iconColors.first, double.infinity);
  for (final value in iconColors) {
    final distance = _distance(wanted, _perceived(Color(value)));
    if (distance < least) (best, least) = (value, distance);
  }
  return best;
}

double _distance(List<double> a, List<double> b) => [
  for (var i = 0; i < 3; i++) (a[i] - b[i]) * (a[i] - b[i]),
].reduce((sum, part) => sum + part);

double _linear(double part) => part <= 0.04045
    ? part / 12.92
    : pow((part + 0.055) / 1.055, 2.4).toDouble();

// oklab, equal steps in it look equal. lightness counts half, a wrong hue shows first
List<double> _perceived(Color color) {
  final (r, g, b) = (_linear(color.r), _linear(color.g), _linear(color.b));
  double cone(double x, double y, double z) =>
      pow(x * r + y * g + z * b, 1 / 3).toDouble();
  final l = cone(0.4122214708, 0.5363325363, 0.0514459929);
  final m = cone(0.2119034982, 0.6806995451, 0.1073969566);
  final s = cone(0.0883024619, 0.2817188376, 0.6299787005);
  return [
    (0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s) / 2,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  ];
}
