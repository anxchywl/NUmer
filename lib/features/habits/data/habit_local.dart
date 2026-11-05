import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';

import '../models/habit.dart';
import '../models/habit_rule.dart';

Map<String, double> decodeHabitDays(String json) {
  if (json.isEmpty) return {};
  try {
    final decoded = jsonDecode(json);
    if (decoded is! Map) return {};
    return {
      for (final MapEntry(:key, :value) in decoded.entries)
        if (value is num) '$key': value.toDouble(),
    };
  } on FormatException {
    return {};
  }
}

List<HabitRule> decodeHabitRules(String json) {
  if (json.isEmpty) return const [];
  try {
    final decoded = jsonDecode(json);
    if (decoded is! List) return const [];
    return [for (final one in decoded) ?HabitRule.tryParse(one)]
      ..sort((a, b) => a.until!.compareTo(b.until!));
  } on FormatException {
    return const [];
  }
}

String encodeHabitRules(List<HabitRule> rules) =>
    rules.isEmpty ? '' : jsonEncode([for (final rule in rules) rule.toJson()]);

// the history on the device is newer than the summary kept with the habit
Map<String, double> _daysOf(LocalHabit local) {
  final days = decodeHabitDays(local.last7Json);
  final resetAtMs = local.resetAtMs ?? 0;
  // a day taken back may still stand in the summary a pull brought
  final history = LocalDatabase.instance.habitHistoryForHabit(
    local.id,
    includeDeleted: true,
  );
  for (final entry in history) {
    if (resetAtMs > 0 && entry.updatedAtMs < resetAtMs) continue;
    final value = entry.value ?? 0;
    if (entry.deleted || value <= 0) {
      days.remove(entry.dateKey);
    } else {
      days[entry.dateKey] = value;
    }
  }
  return days;
}

T _at<T>(List<T> values, int index) =>
    values[index.clamp(0, values.length - 1)];

Habit habitOf(LocalHabit local) {
  final period = local.frequencyPeriodIndex;
  final endDateMs = local.endDateMs;
  return Habit(
    id: local.id,
    name: local.name,
    color: Color(local.colorValue),
    iconCodePoint: local.iconCodePoint,
    iconFamily: local.iconFamily,
    iconPackage: local.iconPackage,
    category: local.category,
    type: _at(HabitType.values, local.typeIndex),
    targetValue: local.targetValue,
    unit: local.unit,
    comparator: _at(HabitComparator.values, local.comparatorIndex),
    frequencyType: _at(HabitFrequencyType.values, local.frequencyTypeIndex),
    weekDays: local.weekDays.toSet(),
    intervalDays: local.intervalDays,
    frequencyPeriod: period == null ? null : _at(HabitPeriod.values, period),
    frequencyGoal: local.frequencyGoal,
    startDate: DateTime.fromMillisecondsSinceEpoch(local.startDateMs),
    endDate: endDateMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(endDateMs),
    totalCompletions: local.totalCompletions,
    currentStreak: local.currentStreak,
    longestStreak: local.longestStreak,
    sortOrder: local.sortOrder,
    last7: _daysOf(local),
    archived: local.archived,
    createdAt: DateTime.fromMillisecondsSinceEpoch(local.createdAtMs),
    connectedCourseIds: local.connectedCourseIds,
    previousRules: decodeHabitRules(local.rulesJson),
  );
}

LocalHabit newLocalHabit(String uid, Habit habit, int nowMs) => LocalHabit(
  id: habit.id,
  uid: uid,
  updatedAtMs: nowMs,
  name: habit.name,
  colorValue: habit.color.toARGB32(),
  iconCodePoint: habit.iconCodePoint,
  iconFamily: habit.iconFamily,
  iconPackage: habit.iconPackage,
  category: habit.category,
  typeIndex: habit.type.index,
  targetValue: habit.targetValue,
  unit: habit.unit,
  comparatorIndex: habit.comparator.index,
  frequencyTypeIndex: habit.frequencyType.index,
  weekDays: habit.weekDays.toList(),
  intervalDays: habit.intervalDays,
  frequencyPeriodIndex: habit.frequencyPeriod?.index,
  frequencyGoal: habit.frequencyGoal,
  startDateMs: habit.startDate.millisecondsSinceEpoch,
  endDateMs: habit.endDate?.millisecondsSinceEpoch,
  totalCompletions: habit.totalCompletions,
  currentStreak: habit.currentStreak,
  longestStreak: habit.longestStreak,
  sortOrder: habit.sortOrder,
  last7Json: jsonEncode(habit.last7),
  archived: habit.archived,
  createdAtMs: habit.createdAt.millisecondsSinceEpoch,
  connectedCourseIds: habit.connectedCourseIds,
  rulesJson: encodeHabitRules(habit.previousRules),
);

List<Habit> sortedHabits(Iterable<LocalHabit> locals) =>
    locals.map(habitOf).toList()..sort((a, b) {
      final byOrder = a.sortOrder.compareTo(b.sortOrder);
      return byOrder != 0 ? byOrder : a.createdAt.compareTo(b.createdAt);
    });
