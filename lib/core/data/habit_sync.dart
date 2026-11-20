import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities.dart';

Map<String, dynamic> habitToRemote(LocalHabit habit) {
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
    'fp': habit.frequencyPeriodIndex,
    'fg': habit.frequencyGoal,
    'sd': Timestamp.fromMillisecondsSinceEpoch(habit.startDateMs),
    'ed': habit.endDateMs != null
        ? Timestamp.fromMillisecondsSinceEpoch(habit.endDateMs!)
        : null,
    'st': {
      'tc': habit.totalCompletions,
      'cs': habit.currentStreak,
      'ls': habit.longestStreak,
    },
    'so': habit.sortOrder,
    'l7': habit.last7Json.isNotEmpty ? _decodeJsonMap(habit.last7Json) : {},
    'ar': habit.archived,
    'cr': Timestamp.fromMillisecondsSinceEpoch(habit.createdAtMs),
    'cc': habit.connectedCourseIds,
    'rs': resetAtMs != null
        ? Timestamp.fromMillisecondsSinceEpoch(resetAtMs)
        : null,
    'deleted': habit.deleted,
    'updatedAt': FieldValue.serverTimestamp(),
  };
  payload.removeWhere((_, value) => value == null);
  return payload;
}

Map<String, dynamic>? _decodeJsonMap(String json) {
  if (json.isEmpty) return null;
  try {
    final decoded = jsonDecode(json);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  } on FormatException {
    return null;
  }
}
