import 'package:flutter/material.dart';
import 'package:numer_app/core/data/calendar_days.dart';

import 'habit_rule.dart';

enum HabitType {
  yesNo,
  numeric, // At least X count
  time, // At least X duration
}

enum HabitComparator { atLeast, lessThan, exactly, any }

enum HabitFrequencyType {
  daily,
  specificDays,
  interval, // Every N days
  repeatsInPeriod, // X times per period
}

enum HabitPeriod { week, month, year }

// a value left out of copyWith, null clears it
const _kept = Object();

class Habit {
  final String id;
  final String name;
  final Color color;
  final int iconCodePoint;
  final String? iconFamily;
  final String? iconPackage;

  // Category
  final String category; // "Health", "Work", or "Custom"

  // Details
  final HabitType type;
  final double targetValue; // 1.0 for YesNo, N for numeric/time
  final String? unit; // "pages", "mins", etc.
  final HabitComparator comparator;

  // Frequency
  final HabitFrequencyType frequencyType;
  final Set<int> weekDays; // 1-7 for specificDays
  final int intervalDays; // for interval type
  final HabitPeriod? frequencyPeriod; // for repeatsInPeriod
  final int? frequencyGoal; // X times per period

  // Schedule
  final DateTime startDate;
  final DateTime? endDate;

  // Stats
  final int totalCompletions;
  final int currentStreak;
  final int longestStreak;
  final int sortOrder;

  // Last 7 days history (cached for UI)
  final Map<String, double> last7;

  final bool archived;
  final DateTime createdAt;

  // Connected Courses (for Time habits)
  final List<String> connectedCourseIds;

  // what earlier days were asked, before each edit
  final List<HabitRule> previousRules;

  Habit({
    required this.id,
    required this.name,
    required this.color,
    required this.iconCodePoint,
    this.iconFamily,
    this.iconPackage,
    required this.category,
    required this.type,
    required this.targetValue,
    this.unit,
    required this.comparator,
    required this.frequencyType,
    this.weekDays = const {},
    this.intervalDays = 0,
    this.frequencyPeriod,
    this.frequencyGoal,
    required this.startDate,
    this.endDate,
    this.totalCompletions = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.sortOrder = 0,
    this.last7 = const {},
    this.archived = false,
    required this.createdAt,
    this.connectedCourseIds = const [],
    this.previousRules = const [],
  });

  bool get isDaily => frequencyType == HabitFrequencyType.daily;

  // what the habit asks for now, or from tomorrow after an edit of a logged day
  HabitRule get rule => HabitRule(
    type: type,
    target: targetValue,
    unit: unit ?? '',
    comparator: comparator,
    frequency: frequencyType,
    days: weekDays,
    work: intervalDays,
    goal: frequencyGoal,
    period: frequencyPeriod ?? HabitPeriod.week,
    cycleStart: startDate.startOfDay,
  );

  // the rules of the past are kept from the oldest to the newest
  HabitRule ruleOn(DateTime day) {
    final date = day.startOfDay;
    for (final past in previousRules) {
      if (date.isBefore(past.until!)) return past;
    }
    return rule;
  }

  // the habit as that day knows it, only to show or log that day
  Habit asOf(DateTime day) {
    final date = day.startOfDay;
    if (previousRules.every((past) => !date.isBefore(past.until!))) return this;
    final then = ruleOn(day);
    return copyWith(
      type: then.type,
      targetValue: then.target,
      unit: then.unit,
      comparator: then.comparator,
      frequencyType: then.frequency,
      weekDays: then.days,
      intervalDays: then.work,
      frequencyGoal: then.goal,
      frequencyPeriod: then.period,
      previousRules: const [],
    );
  }

  bool isScheduledFor(DateTime date) {
    final day = date.startOfDay;
    if (day.isBefore(startDate.startOfDay)) return false;
    if (endDate != null && day.isAfter(endDate!.startOfDay)) return false;
    return ruleOn(day).asks(day);
  }

  // a habit that met the goal of its period is hidden for the rest of it
  bool isGoalMetForPeriod(
    Map<String, double> completionMap,
    DateTime forDate, {
    bool mondayFirst = true,
  }) {
    final asked = ruleOn(forDate);
    if (!asked.isByPeriod) return false;

    final (periodStart, periodEnd) = switch (asked.period) {
      HabitPeriod.week => _weekOf(forDate, mondayFirst),
      HabitPeriod.month => (
        DateTime(forDate.year, forDate.month),
        DateTime(forDate.year, forDate.month + 1, 0),
      ),
      HabitPeriod.year => (
        DateTime(forDate.year),
        DateTime(forDate.year, 12, 31),
      ),
    };

    var count = 0;
    for (final MapEntry(:key, :value) in completionMap.entries) {
      final day = DateTime.tryParse(key);
      if (day == null) continue;
      if (day.isBefore(periodStart) || day.isAfter(periodEnd)) continue;
      if (ruleOn(day).isMet(value)) count++;
    }
    return count >= asked.goalOn(forDate)!;
  }

  static (DateTime, DateTime) _weekOf(DateTime day, bool mondayFirst) {
    final first = day.startOfDay.addDays(
      -(mondayFirst ? day.weekday - 1 : day.weekday % 7),
    );
    return (first, first.addDays(6));
  }

  Habit copyWith({
    String? id,
    String? name,
    Color? color,
    int? iconCodePoint,
    Object? iconFamily = _kept,
    Object? iconPackage = _kept,
    String? category,
    HabitType? type,
    double? targetValue,
    String? unit,
    HabitComparator? comparator,
    HabitFrequencyType? frequencyType,
    Set<int>? weekDays,
    int? intervalDays,
    Object? frequencyPeriod = _kept,
    Object? frequencyGoal = _kept,
    DateTime? startDate,
    Object? endDate = _kept,
    int? totalCompletions,
    int? currentStreak,
    int? longestStreak,
    int? sortOrder,
    Map<String, double>? last7,
    bool? archived,
    DateTime? createdAt,
    List<String>? connectedCourseIds,
    List<HabitRule>? previousRules,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFamily: identical(iconFamily, _kept)
          ? this.iconFamily
          : iconFamily as String?,
      iconPackage: identical(iconPackage, _kept)
          ? this.iconPackage
          : iconPackage as String?,
      category: category ?? this.category,
      type: type ?? this.type,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      comparator: comparator ?? this.comparator,
      frequencyType: frequencyType ?? this.frequencyType,
      weekDays: weekDays ?? this.weekDays,
      intervalDays: intervalDays ?? this.intervalDays,
      frequencyPeriod: identical(frequencyPeriod, _kept)
          ? this.frequencyPeriod
          : frequencyPeriod as HabitPeriod?,
      frequencyGoal: identical(frequencyGoal, _kept)
          ? this.frequencyGoal
          : frequencyGoal as int?,
      startDate: startDate ?? this.startDate,
      endDate: identical(endDate, _kept) ? this.endDate : endDate as DateTime?,
      totalCompletions: totalCompletions ?? this.totalCompletions,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      sortOrder: sortOrder ?? this.sortOrder,
      last7: last7 ?? this.last7,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      connectedCourseIds: connectedCourseIds ?? this.connectedCourseIds,
      previousRules: previousRules ?? this.previousRules,
    );
  }
}
