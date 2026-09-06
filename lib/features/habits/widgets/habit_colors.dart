import 'dart:math';

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../models/habit_category.dart';

// the least contrast of an icon with its tint
const _readable = 2.2;

// the least contrast of a bold number with its circle
const _legible = 3.0;

bool _isDark(ColorScheme scheme) => scheme.brightness == Brightness.dark;

// the soft disc behind the icon of a habit
Color habitTint(ColorScheme scheme, Color color) => Color.alphaBlend(
  color.withValues(alpha: _isDark(scheme) ? 0.22 : 0.14),
  scheme.surfaceContainerLow,
);

// the habit's own hue, moved until it reads on its tint
Color habitInk(ColorScheme scheme, Color color) {
  final tint = habitTint(scheme, color);
  final (end, start) = _isDark(scheme)
      ? (scheme.onSurface, 0.2)
      : (scheme.shadow, 0.12);
  for (var share = start; share < 1; share += 0.08) {
    final ink = Color.lerp(color, end, share)!;
    if (_contrast(ink, tint) >= _readable) return ink;
  }
  return end;
}

double _contrast(Color a, Color b) {
  final (first, second) = (a.computeLuminance(), b.computeLuminance());
  return (max(first, second) + 0.05) / (min(first, second) + 0.05);
}

// a dot of a colour that would vanish on the sheet gets an outline
bool isHabitDotFaint(ColorScheme scheme, Color color) =>
    _contrast(color, scheme.surface) < 1.25;

// a mark on the full colour of a habit, the light one unless the colour is pale
Color habitMark(ColorScheme scheme, Color color) {
  final light = _isDark(scheme) ? scheme.onSurface : scheme.surface;
  final dark = _isDark(scheme) ? scheme.surface : scheme.onSurface;
  return color.computeLuminance() > 0.6 ? dark : light;
}

// a number needs more contrast than an icon, so a middle colour takes the dark one
Color habitDigit(ColorScheme scheme, Color fill) {
  final mark = habitMark(scheme, fill);
  if (_contrast(mark, fill) >= _legible) return mark;
  final other = mark == scheme.surface ? scheme.onSurface : scheme.surface;
  return _contrast(other, fill) > _contrast(mark, fill) ? other : mark;
}

IconData habitIcon(Habit habit) => storedIcon(
  habit.iconCodePoint,
  family: habit.iconFamily,
  package: habit.iconPackage,
);
