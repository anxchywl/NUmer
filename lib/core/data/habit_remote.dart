import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';

Map<String, dynamic> habitToRemote(LocalHabit habit, Set<String> takenBack) {
  final resetAtMs = habit.resetAtMs;
  final payload = {
    'n': habit.name,
    'cl': habit.colorValue,
    'ic': habit.iconCodePoint,
    'if': habit.iconFamily,
    'ip': habit.iconPackage,
    'ca': habit.category,
    't': habit.typeIndex,
    'tv': habit.targetValue,
    'u': habit.unit,
    'co': habit.comparatorIndex,
    'fq': habit.frequencyTypeIndex,
    'wd': habit.weekDays,
    'iv': habit.intervalDays,
    'sd': Timestamp.fromMillisecondsSinceEpoch(habit.startDateMs),
    'st': {
      'tc': habit.totalCompletions,
      'cs': habit.currentStreak,
      'ls': habit.longestStreak,
    },
    'so': habit.sortOrder,
    'l7': {
      ..._decodeJsonMap(habit.last7Json),
      // a merge keeps every day it is not told to remove
      for (final day in takenBack) day: FieldValue.delete(),
    },
    'ar': habit.archived,
    'cr': Timestamp.fromMillisecondsSinceEpoch(habit.createdAtMs),
    'cc': habit.connectedCourseIds,
    'ru': _decodeRules(habit.rulesJson),
    'rs': resetAtMs != null
        ? Timestamp.fromMillisecondsSinceEpoch(resetAtMs)
        : null,
    'deleted': habit.deleted,
    'updatedAt': FieldValue.serverTimestamp(),
  };
  payload.removeWhere((_, value) => value == null);
  final endDateMs = habit.endDateMs;
  // sent as null when cleared, a merge would keep the old value
  return {
    ...payload,
    'fp': habit.frequencyPeriodIndex,
    'fg': habit.frequencyGoal,
    'ed': endDateMs == null
        ? null
        : Timestamp.fromMillisecondsSinceEpoch(endDateMs),
  };
}

// days the history of this device knows to be empty, whatever the day map says
Set<String> habitDaysTakenBack(LocalDatabase db, LocalHabit habit) => {
  for (final entry in db.habitHistoryForHabit(habit.id, includeDeleted: true))
    if ((entry.deleted || (entry.value ?? 0) <= 0) &&
        entry.updatedAtMs >= (habit.resetAtMs ?? 0))
      entry.dateKey,
};

Map<String, dynamic> _decodeJsonMap(String json) {
  if (json.isEmpty) return {};
  try {
    final decoded = jsonDecode(json);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : {};
  } on FormatException {
    return {};
  }
}

List<dynamic> _decodeRules(String json) {
  if (json.isEmpty) return const [];
  try {
    final decoded = jsonDecode(json);
    return decoded is List ? decoded : const [];
  } on FormatException {
    return const [];
  }
}
