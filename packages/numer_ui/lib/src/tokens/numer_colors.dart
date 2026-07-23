import 'package:flutter/material.dart';

class NumerColors extends ThemeExtension<NumerColors> {
  const NumerColors({
    required this.success,
    required this.warning,
    required this.gold,
    required this.silver,
    required this.bronze,
    required this.onMedal,
    required this.live,
  });

  static const NumerColors light = NumerColors(
    success: Color(0xFF0F6B2E),
    warning: Color(0xFF8A4B00),
    gold: Color(0xFFE2A72E),
    silver: Color(0xFFA9AEB8),
    bronze: Color(0xFFC48350),
    onMedal: Color(0xFF1A1B20),
    live: Color(0xFF4CAF50),
  );

  static const NumerColors dark = NumerColors(
    success: Color(0xFF81C995),
    warning: Color(0xFFFDD663),
    gold: Color(0xFFD6AC4C),
    silver: Color(0xFF9BA0AA),
    bronze: Color(0xFFB57C50),
    onMedal: Color(0xFF1A1B20),
    live: Color(0xFF4CAF50),
  );

  final Color success;
  final Color warning;

  // the first three places of a leaderboard and the number on them
  final Color gold;
  final Color silver;
  final Color bronze;
  final Color onMedal;

  // somebody studies right now, only as a light and never as text
  final Color live;

  @override
  NumerColors copyWith({
    Color? success,
    Color? warning,
    Color? gold,
    Color? silver,
    Color? bronze,
    Color? onMedal,
    Color? live,
  }) {
    return NumerColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      gold: gold ?? this.gold,
      silver: silver ?? this.silver,
      bronze: bronze ?? this.bronze,
      onMedal: onMedal ?? this.onMedal,
      live: live ?? this.live,
    );
  }

  @override
  NumerColors lerp(NumerColors? other, double t) {
    if (other == null) return this;
    return NumerColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      silver: Color.lerp(silver, other.silver, t)!,
      bronze: Color.lerp(bronze, other.bronze, t)!,
      onMedal: Color.lerp(onMedal, other.onMedal, t)!,
      live: Color.lerp(live, other.live, t)!,
    );
  }
}
