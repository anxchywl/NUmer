import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/course_format.dart';

// straight line distance in 8 bit rgb, enough to catch near twins
double _distance(Color a, Color b) {
  final r = a.r - b.r;
  final g = a.g - b.g;
  final blue = a.b - b.b;
  return 255 * math.sqrt(r * r + g * g + blue * blue);
}

void main() {
  test('no two course colour choices look alike', () {
    for (final (index, color) in courseColorChoices.indexed) {
      for (final other in courseColorChoices.skip(index + 1)) {
        expect(
          _distance(color, other),
          greaterThan(35),
          reason: '${color.toARGB32()} and ${other.toARGB32()}',
        );
      }
    }
  });
}
