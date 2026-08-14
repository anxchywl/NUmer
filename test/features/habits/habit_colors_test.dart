import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/habits/create/habit_category_choices.dart';
import 'package:numer_app/features/habits/widgets/habit_colors.dart';

double _contrast(Color a, Color b) {
  final lights = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (lights.last + 0.05) / (lights.first + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 59, 130, 246),
      brightness: brightness,
    );

    test('any colour reads on its tint in ${brightness.name}', () {
      for (var hue = 0.0; hue < 360; hue += 30) {
        for (final strength in [0.0, 0.5, 1.0]) {
          for (final value in [0.0, 0.5, 1.0]) {
            final color = HSVColor.fromAHSV(1, hue, strength, value).toColor();
            final ink = habitInk(scheme, color);
            expect(
              _contrast(ink, habitTint(scheme, color)),
              greaterThanOrEqualTo(2.2),
              reason: '$color',
            );
          }
        }
      }
    });

    test('the colours habits already have look the same in '
        '${brightness.name}', () {
      final isDark = brightness == Brightness.dark;
      for (final category in habitCategoryChoices) {
        final before = isDark
            ? Color.lerp(category.color, scheme.onSurface, 0.2)
            : Color.lerp(category.color, scheme.shadow, 0.12);
        expect(habitInk(scheme, category.color), before);
      }
    });
  }
}
