import 'package:flutter/material.dart';

import 'package:numer_app/features/courses/courses.dart';

// neighbours in a week differ most, the pale yellow comes last
const _order = [4, 1, 8, 12, 6, 3, 9, 11, 10, 5, 7, 0, 2];

class ClassColor {
  ClassColor(BuildContext context, int index)
    : full = courseColorChoices[_order[index % _order.length]],
      _scheme = Theme.of(context).colorScheme;

  final Color full;
  final ColorScheme _scheme;

  bool get _isDark => _scheme.brightness == Brightness.dark;

  Color get tint => _over(_isDark ? 0.38 : 0.26);

  // of a place the class could take
  Color get faint => _over(_isDark ? 0.14 : 0.08);

  // for words, dark enough to be read
  Color get ink => Color.lerp(_scheme.onSurface, full, _isDark ? 0.6 : 0.72)!;

  Color _over(double alpha) =>
      Color.alphaBlend(full.withValues(alpha: alpha), _scheme.surface);
}
