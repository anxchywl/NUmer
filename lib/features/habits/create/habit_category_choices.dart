import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/habit_category.dart';

// stored with each habit, so they stay the same in every theme
const habitColors = [
  Color.fromARGB(255, 239, 68, 68),
  Color.fromARGB(255, 249, 115, 22),
  Color.fromARGB(255, 245, 158, 11),
  Color.fromARGB(255, 250, 204, 21),
  Color.fromARGB(255, 16, 185, 129),
  Color.fromARGB(255, 6, 182, 212),
  Color.fromARGB(255, 59, 130, 246),
  Color.fromARGB(255, 168, 85, 247),
  Color.fromARGB(255, 236, 72, 153),
  Color.fromARGB(255, 100, 116, 139),
];

HabitCategory _own(String name, IconData icon, int color) => HabitCategory(
  id: name,
  name: name,
  color: habitColors[color],
  iconCodePoint: icon.codePoint,
  isCustom: false,
);

// stored by their english names, shown in the language of the app
final habitCategoryChoices = [
  _own('Study', Icons.school_outlined, 6),
  _own('Sports', Icons.fitness_center_outlined, 2),
  _own('Quit a bad habit', Icons.block_outlined, 0),
  _own('Home', Icons.home_outlined, 9),
  _own('Health', Icons.favorite_border, 4),
  _own('Work', Icons.work_outline, 5),
];

String habitCategoryName(AppLocalizations l10n, String name) => switch (name) {
  'Study' => l10n.habitCategoryStudy,
  'Sports' => l10n.habitCategorySports,
  'Quit a bad habit' => l10n.habitCategoryQuitBadHabit,
  'Home' => l10n.habitCategoryHome,
  'Health' => l10n.habitCategoryHealth,
  'Work' => l10n.habitCategoryWork,
  _ => name,
};

const habitCategoryIcons = [
  Icons.star,
  Icons.local_fire_department,
  Icons.check_circle,
  Icons.calendar_today,
  Icons.access_time,
  Icons.track_changes,
  Icons.bolt,
  Icons.favorite_border,
  Icons.psychology,
  Icons.fitness_center,
  Icons.menu_book,
  Icons.eco,
  Icons.water_drop,
  Icons.nightlight_round,
  Icons.wb_sunny,
  Icons.directions_walk,
  Icons.emoji_events,
  Icons.notifications,
  Icons.edit,
  Icons.trending_up,
  Icons.shield,
  Icons.battery_charging_full,
  Icons.sentiment_satisfied,
  Icons.rocket_launch,
  Icons.coffee,
  Icons.apple,
  Icons.lunch_dining,
  Icons.bakery_dining,
  Icons.wine_bar,
  Icons.medication,
  Icons.medical_services,
  Icons.health_and_safety,
  Icons.self_improvement,
  Icons.directions_bike,
  Icons.pool,
  Icons.accessibility_new,
  Icons.spa,
  Icons.music_note,
  Icons.headphones,
  Icons.palette,
  Icons.camera_alt,
  Icons.code,
  Icons.laptop,
  Icons.account_balance_wallet,
  Icons.savings,
  Icons.shopping_cart,
  Icons.bed,
];
