import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../models/habit_category.dart';

bool _isDark(ColorScheme scheme) => scheme.brightness == Brightness.dark;

// the soft disc behind the icon of a habit
Color habitTint(ColorScheme scheme, Color color) => Color.alphaBlend(
  color.withValues(alpha: _isDark(scheme) ? 0.22 : 0.14),
  scheme.surfaceContainerLow,
);

// the habit's own hue, moved until it reads on its tint
Color habitInk(ColorScheme scheme, Color color) => _isDark(scheme)
    ? Color.lerp(color, scheme.onSurface, 0.2)!
    : Color.lerp(color, scheme.shadow, 0.12)!;

// a mark on the full colour of a habit, the light one unless the colour is pale
Color habitMark(ColorScheme scheme, Color color) {
  final light = _isDark(scheme) ? scheme.onSurface : scheme.surface;
  final dark = _isDark(scheme) ? scheme.surface : scheme.onSurface;
  return color.computeLuminance() > 0.6 ? dark : light;
}

IconData habitIcon(Habit habit) => storedIcon(
  habit.iconCodePoint,
  family: habit.iconFamily,
  package: habit.iconPackage,
);
