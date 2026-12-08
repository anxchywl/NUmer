import 'package:flutter/material.dart';

// stored icons keep only their code, an old one may miss its font
IconData storedIcon(int codePoint, {String? family, String? package}) =>
    IconData(
      codePoint,
      fontFamily: family ?? 'MaterialIcons',
      fontPackage: package,
    );

class HabitCategory {
  final String id;
  final String name;
  final Color color;
  final int iconCodePoint;
  final bool isCustom;

  const HabitCategory({
    required this.id,
    required this.name,
    required this.color,
    required this.iconCodePoint,
    this.isCustom = true,
  });

  IconData get icon => storedIcon(iconCodePoint);
}
