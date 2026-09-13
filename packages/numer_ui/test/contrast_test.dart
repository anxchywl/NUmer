import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';

const _accentPresets = [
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
];

double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return (max(a, b) + 0.05) / (min(a, b) + 0.05);
}

// every hue, pale to strong and dark to light, as the picker offers them
final _anyAccent = [
  for (var hue = 0.0; hue < 360; hue += 30)
    for (final saturation in [0.0, 0.08, 0.3, 1.0])
      for (final value in [0.0, 0.3, 0.7, 1.0])
        HSVColor.fromAHSV(1, hue, saturation, value).toColor(),
];

void main() {
  for (final brightness in Brightness.values) {
    test('any accent reads everywhere in ${brightness.name}', () {
      for (final accent in _anyAccent) {
        final scheme = NumerTheme.build(
          seed: accent,
          brightness: brightness,
        ).colorScheme;
        final pages = [scheme.surface, scheme.surfaceContainerLow];
        for (final (ink, page, least) in [
          for (final page in pages) (scheme.primary, page, 4.5),
          (scheme.primary, scheme.surfaceContainerHighest, 4.5),
          (scheme.onPrimary, scheme.primary, 4.5),
          (scheme.onPrimaryContainer, scheme.primaryContainer, 4.5),
          for (final page in pages) (scheme.onSurface, page, 7.0),
          for (final page in pages) (scheme.onSurfaceVariant, page, 4.5),
        ]) {
          expect(
            _contrast(ink, page),
            greaterThanOrEqualTo(least),
            reason: '$ink on $page for $accent',
          );
        }
      }
    });
  }

  test('a grey accent stays grey', () {
    for (final value in [0.0, 0.5, 1.0]) {
      final primary = NumerTheme.build(
        seed: HSVColor.fromAHSV(1, 0, 0, value).toColor(),
        brightness: Brightness.light,
      ).colorScheme.primary;
      expect(HSVColor.fromColor(primary).saturation, lessThan(0.2));
    }
  });

  for (final preset in _accentPresets) {
    for (final brightness in Brightness.values) {
      final name = '${preset.toRadixString(16)} ${brightness.name}';

      test('contrast holds for $name', () {
        final scheme = ColorScheme.fromSeed(
          seedColor: Color(preset),
          brightness: brightness,
        );
        final semantic = brightness == Brightness.dark
            ? NumerColors.dark
            : NumerColors.light;
        final surfaces = {
          'surface': scheme.surface,
          'surfaceContainerHighest': scheme.surfaceContainerHighest,
        };
        final texts = {
          'onSurface': scheme.onSurface,
          'onSurfaceVariant': scheme.onSurfaceVariant,
          'error': scheme.error,
          'success': semantic.success,
          'warning': semantic.warning,
        };

        for (final surface in surfaces.entries) {
          for (final text in texts.entries) {
            expect(
              _contrast(text.value, surface.value),
              greaterThanOrEqualTo(4.5),
              reason: '${text.key} on ${surface.key}',
            );
          }
        }
        for (final medal in [semantic.gold, semantic.silver, semantic.bronze]) {
          expect(
            _contrast(semantic.onMedal, medal),
            greaterThanOrEqualTo(4.5),
            reason: 'onMedal on $medal',
          );
        }
        expect(
          _contrast(scheme.primary, scheme.surface),
          greaterThanOrEqualTo(3),
          reason: 'primary on surface',
        );
      });
    }
  }
}
