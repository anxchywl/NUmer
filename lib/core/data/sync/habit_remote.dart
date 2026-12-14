import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/entities/habit_category_entity.dart';
import 'package:numer_app/core/data/storage/local_database.dart';

const _days = 'l7';
const _dates = {'sd', 'ed', 'cr', 'rs'};

// sent as null when cleared, a merge would keep the old value
const _clearable = {'ed', 'fg', 'fp'};

// a goal, a schedule and a look mean something only as a whole
const _together = [
  {'t', 'tv', 'u', 'co'},
  {'fq', 'wd', 'iv', 'fp', 'fg'},
  {'ca', 'cl', 'ic', 'if', 'ip'},
];

// everything but the days, as plain json
Map<String, Object?> _fields(LocalHabit habit) => {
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
  'sd': habit.startDateMs,
  'ed': habit.endDateMs,
  if (habit.datesJson.isNotEmpty) 'dk': _decodeList(habit.datesJson),
  'st': {
    'tc': habit.totalCompletions,
    'cs': habit.currentStreak,
    'ls': habit.longestStreak,
  },
  'so': habit.sortOrder,
  'ar': habit.archived,
  'cr': habit.createdAtMs,
  'cc': habit.connectedCourseIds,
  'ru': _decodeList(habit.rulesJson),
  'rs': habit.resetAtMs,
};

Object? _sent(String key, Object? value) => _dates.contains(key) && value is int
    ? Timestamp.fromMillisecondsSinceEpoch(value)
    : value;

// the whole habit, for a server that may not have it yet
Map<String, dynamic> habitToRemote(LocalHabit habit, Set<String> takenBack) => {
  for (final MapEntry(:key, :value) in _fields(habit).entries)
    if (value != null || _clearable.contains(key)) key: _sent(key, value),
  _days: {
    ..._decodeMap(habit.last7Json),
    // a merge keeps every day it is not told to remove
    for (final day in takenBack) day: FieldValue.delete(),
  },
  // never sent as false, that would revive a habit deleted on another device
  if (habit.deleted) 'deleted': true,
  'updatedAt': FieldValue.serverTimestamp(),
};

// what to remember as the copy of the server once it holds this habit
String habitSynced(LocalHabit habit) =>
    jsonEncode({..._fields(habit), _days: _decodeMap(habit.last7Json)});

// the fields and days that differ from the server's copy, as an update by path, and that copy
// without them: until the server answers nobody knows which of the two it holds
({Map<String, dynamic> update, String synced}) habitChanges(
  LocalHabit habit,
  Set<String> takenBack,
) {
  final synced = _decodeMap(habit.syncedJson!);
  final fields = _fields(habit);
  bool differs(String key) =>
      !synced.containsKey(key) || !_isSame(synced[key], fields[key]);
  final changed = fields.keys.where(differs).toSet();
  for (final group in _together) {
    if (group.any(changed.contains)) changed.addAll(group);
  }

  final days = _decodeMap(habit.last7Json)
    ..removeWhere((day, _) => takenBack.contains(day));
  final known = Map<String, dynamic>.from(synced[_days] as Map? ?? {});
  final changedDays = {
    for (final day in {...days.keys, ...known.keys})
      if (known[day] == null || !_isSame(known[day], days[day])) day,
  };

  return (
    update: {
      for (final key in changed) key: _sent(key, fields[key]),
      for (final day in changedDays)
        '$_days.$day': days[day] ?? FieldValue.delete(),
      if (habit.deleted) 'deleted': true,
      // also when nothing differs, so that the next pull brings the server's copy
      'updatedAt': FieldValue.serverTimestamp(),
    },
    synced: jsonEncode({
      ...synced..removeWhere((key, _) => changed.contains(key)),
      // null stands for a day that may be there or not
      _days: {...known, for (final day in changedDays) day: null},
    }),
  );
}

Map<String, dynamic> habitCategoryToRemote(LocalHabitCategory category) => {
  'name': category.name,
  'color': category.colorValue,
  'iconCodePoint': category.iconCodePoint,
  'createdAt': category.createdAtMs,
  'deleted': category.deleted,
  'updatedAt': FieldValue.serverTimestamp(),
};

// the server orders the keys of a map its own way and may send 1.0 as 1
bool _isSame(Object? a, Object? b) => switch ((a, b)) {
  (final num a, final num b) => a == b,
  (final List a, final List b) =>
    a.length == b.length &&
        [
          for (var i = 0; i < a.length; i++) i,
        ].every((i) => _isSame(a[i], b[i])),
  (final Map a, final Map b) =>
    a.length == b.length &&
        a.keys.every((key) => b.containsKey(key) && _isSame(a[key], b[key])),
  _ => a == b,
};

// days the history of this device knows to be empty, whatever the day map says
Set<String> habitDaysTakenBack(LocalDatabase db, LocalHabit habit) => {
  for (final entry in db.habitHistoryForHabit(habit.id, includeDeleted: true))
    if ((entry.deleted || (entry.value ?? 0) <= 0) &&
        entry.updatedAtMs >= (habit.resetAtMs ?? 0))
      entry.dateKey,
};

Map<String, dynamic> _decodeMap(String json) =>
    _decode<Map<String, dynamic>>(json) ?? {};

List<dynamic> _decodeList(String json) => _decode<List>(json) ?? const [];

T? _decode<T>(String json) {
  if (json.isEmpty) return null;
  try {
    final decoded = jsonDecode(json);
    return decoded is T ? decoded : null;
  } on FormatException {
    return null;
  }
}
