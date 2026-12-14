import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/entities/habit_category_entity.dart';
import 'package:numer_app/core/data/sync/habit_remote.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/study_sync.dart';
import 'package:numer_app/core/data/sync/sync_parking.dart';

Future<void> applyRemoteHabit(
  LocalDatabase db, {
  required String uid,
  required String id,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  var habit = db.getHabitById(id);
  final resetAtMs = timestampToMs(data['rs'] ?? data['latestResetAt']);
  final localResetAtMs = habit?.resetAtMs ?? 0;

  final statsMap =
      (data['st'] ?? data['stats'] ?? <String, dynamic>{})
          as Map<String, dynamic>;
  final totalCompletions =
      ((statsMap['tc'] ?? statsMap['totalCompletions']) as num?)?.toInt() ?? 0;
  final currentStreak =
      ((statsMap['cs'] ?? statsMap['currentStreak']) as num?)?.toInt() ?? 0;
  final longestStreak =
      ((statsMap['ls'] ?? statsMap['longestStreak']) as num?)?.toInt() ?? 0;

  // parse last7 into a json string
  final last7Raw = data['l7'] ?? data['last7'] ?? {};
  final last7Json = last7Raw is Map ? jsonEncode(last7Raw) : '{}';

  int startDateMs = DateTime.now().millisecondsSinceEpoch;
  if (data['sd'] is Timestamp) {
    startDateMs = (data['sd'] as Timestamp).toDate().millisecondsSinceEpoch;
  } else if (data['startDate'] is Timestamp) {
    startDateMs = (data['startDate'] as Timestamp)
        .toDate()
        .millisecondsSinceEpoch;
  }

  int? endDateMs;
  if (data['ed'] is Timestamp) {
    endDateMs = (data['ed'] as Timestamp).toDate().millisecondsSinceEpoch;
  } else if (!data.containsKey('ed') && data['endDate'] is Timestamp) {
    endDateMs = (data['endDate'] as Timestamp).toDate().millisecondsSinceEpoch;
  }

  int createdAtMs = DateTime.now().millisecondsSinceEpoch;
  if (data['cr'] is Timestamp) {
    createdAtMs = (data['cr'] as Timestamp).toDate().millisecondsSinceEpoch;
  } else if (data['createdAt'] is Timestamp) {
    createdAtMs = (data['createdAt'] as Timestamp)
        .toDate()
        .millisecondsSinceEpoch;
  }

  final weekDaysRaw = data['wd'] ?? data['weekDays'] ?? [];
  final weekDays = (weekDaysRaw as List)
      .map((e) => (e as num).toInt())
      .toList();

  // parse connected course ids
  final ccRaw = data['cc'] ?? data['connectedCourseIds'] ?? [];
  final connectedCourseIds = (ccRaw as List).map((e) => e.toString()).toList();

  final rules = data['ru'];
  final rulesJson = rules is List && rules.isNotEmpty ? jsonEncode(rules) : '';

  final dates = data['dk'];
  final datesJson = dates is List ? jsonEncode(dates) : '';

  if (habit == null) {
    habit = LocalHabit(
      id: id,
      uid: uid,
      updatedAtMs: updatedAt,
      name: (data['n'] ?? data['name'] ?? 'Unnamed') as String,
      colorValue:
          ((data['cl'] ?? data['color']) as num?)?.toInt() ?? 0xFF000000,
      iconCodePoint:
          ((data['ic'] ?? data['iconCodePoint']) as num?)?.toInt() ?? 0xe156,
      iconFamily: data['if'] as String? ?? data['iconFamily'] as String?,
      iconPackage: data['ip'] as String? ?? data['iconPackage'] as String?,
      category: (data['ca'] ?? data['category'] ?? 'Other') as String,
      typeIndex: (data['t'] as num?)?.toInt() ?? 0,
      targetValue: (data['tv'] as num?)?.toDouble() ?? 1.0,
      unit: data['u'] as String? ?? data['unit'] as String?,
      comparatorIndex: (data['co'] as num?)?.toInt() ?? 0,
      frequencyTypeIndex: (data['fq'] as num?)?.toInt() ?? 1,
      weekDays: weekDays,
      intervalDays: (data['iv'] as num?)?.toInt() ?? 1,
      frequencyPeriodIndex: (data['fp'] as num?)?.toInt(),
      frequencyGoal: (data['fg'] as num?)?.toInt(),
      startDateMs: startDateMs,
      endDateMs: endDateMs,
      totalCompletions: totalCompletions,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      sortOrder: (data['so'] as num?)?.toInt() ?? 0,
      last7Json: last7Json,
      archived: data['ar'] == true || data['archived'] == true,
      createdAtMs: createdAtMs,
      connectedCourseIds: connectedCourseIds,
      rulesJson: rulesJson,
      datesJson: datesJson,
      resetAtMs: resetAtMs > 0 ? resetAtMs : null,
      dirty: false,
      deleted: data['deleted'] == true,
    );
    habit.syncedJson = habitSynced(habit);
    await db.putHabit(habit);
    return;
  }

  if (resetAtMs > 0 && resetAtMs > localResetAtMs) {
    await _clearLocalHabitProgressForReset(db, habit, resetAtMs);
  }

  // unsynced edits win, a clean copy takes the server whatever the device clock says
  if (habit.dirty && !await ParkedWrites.healedByRemote(db, habit, updatedAt)) {
    return;
  }

  habit
    ..name = (data['n'] ?? data['name'] ?? habit.name) as String
    ..colorValue =
        ((data['cl'] ?? data['color']) as num?)?.toInt() ?? habit.colorValue
    ..iconCodePoint =
        ((data['ic'] ?? data['iconCodePoint']) as num?)?.toInt() ??
        habit.iconCodePoint
    ..iconFamily = data['if'] as String? ?? data['iconFamily'] as String?
    ..iconPackage = data['ip'] as String? ?? data['iconPackage'] as String?
    ..category = (data['ca'] ?? data['category'] ?? habit.category) as String
    ..typeIndex = (data['t'] as num?)?.toInt() ?? habit.typeIndex
    ..targetValue = (data['tv'] as num?)?.toDouble() ?? habit.targetValue
    ..unit = data['u'] as String? ?? data['unit'] as String?
    ..comparatorIndex = (data['co'] as num?)?.toInt() ?? habit.comparatorIndex
    ..frequencyTypeIndex =
        (data['fq'] as num?)?.toInt() ?? habit.frequencyTypeIndex
    ..weekDays = weekDays
    ..intervalDays = (data['iv'] as num?)?.toInt() ?? habit.intervalDays
    ..frequencyPeriodIndex = (data['fp'] as num?)?.toInt()
    ..frequencyGoal = (data['fg'] as num?)?.toInt()
    ..startDateMs = startDateMs
    ..endDateMs = endDateMs
    ..totalCompletions = totalCompletions
    ..currentStreak = currentStreak
    ..longestStreak = longestStreak
    ..sortOrder = (data['so'] as num?)?.toInt() ?? habit.sortOrder
    ..last7Json = last7Json
    ..archived = data['ar'] == true || data['archived'] == true
    ..createdAtMs = createdAtMs
    ..connectedCourseIds = connectedCourseIds
    ..rulesJson = rulesJson
    ..datesJson = datesJson
    ..deleted = data['deleted'] == true
    ..resetAtMs = resetAtMs > 0 ? resetAtMs : habit.resetAtMs
    ..updatedAtMs = updatedAt
    ..dirty = false
    ..syncedJson = habitSynced(habit);
  await habit.save();
}

Future<void> applyRemoteHabitCategory(
  LocalDatabase db, {
  required String uid,
  required String id,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  final known = db.getHabitCategoryById(id);
  if (known != null &&
      !await takesRemote(db, known, 'habit_categories', updatedAt)) {
    return;
  }
  await db.putHabitCategory(
    LocalHabitCategory(
      id: id,
      uid: uid,
      updatedAtMs: updatedAt,
      name: data['name'] as String? ?? known?.name ?? '',
      colorValue:
          (data['color'] as num?)?.toInt() ?? known?.colorValue ?? 0xFF000000,
      iconCodePoint:
          (data['iconCodePoint'] as num?)?.toInt() ??
          known?.iconCodePoint ??
          0xe237,
      createdAtMs:
          (data['createdAt'] as num?)?.toInt() ??
          known?.createdAtMs ??
          updatedAt,
      dirty: false,
      deleted: data['deleted'] == true,
    ),
  );
}

Future<void> applyRemoteHabitHistory(
  LocalDatabase db, {
  required String uid,
  required String habitId,
  required String dateKey,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  final habit = db.getHabitById(habitId);
  final resetAtMs = habit?.resetAtMs ?? 0;
  if (resetAtMs > 0 && updatedAt < resetAtMs) {
    return;
  }
  final id = '${habitId}_$dateKey';

  var history = db.getHabitHistoryById(id);
  if (history == null) {
    history = LocalHabitHistory(
      id: id,
      uid: uid,
      habitId: habitId,
      dateKey: dateKey,
      completedAtMs: timestampToMs(data['ts'] ?? data['timestamp']),
      updatedAtMs: updatedAt,
      value: (data['v'] ?? data['value'] as num?)?.toDouble() ?? 1.0,
      manualValue: (data['m'] as num?)?.toDouble(),
      note: data['note'] as String?,
      dirty: false,
      deleted: data['deleted'] == true,
    );
    await db.putHabitHistory(history);
    return;
  }

  if (history.dirty &&
      !await ParkedWrites.healedByRemote(db, history, updatedAt)) {
    return;
  }

  history
    ..completedAtMs = timestampToMs(data['ts'] ?? data['timestamp'])
    ..value = (data['v'] ?? data['value'] as num?)?.toDouble() ?? 1.0
    ..manualValue = (data['m'] as num?)?.toDouble()
    ..note = (data['note'] as String?)
    ..deleted = data['deleted'] == true
    ..updatedAtMs = updatedAt
    ..dirty = false;
  await history.save();
}

Future<void> _clearLocalHabitProgressForReset(
  LocalDatabase db,
  LocalHabit habit,
  int resetAtMs,
) async {
  final entries = db
      .habitHistoryForHabit(habit.id, includeDeleted: true)
      .toList();
  for (final entry in entries) {
    await db.habitHistoryBox.delete(entry.id);
  }
  habit
    ..totalCompletions = 0
    ..currentStreak = 0
    ..longestStreak = 0
    ..last7Json = '{}'
    ..resetAtMs = resetAtMs
    ..resetPending = false
    ..updatedAtMs = max(habit.updatedAtMs, resetAtMs)
    ..dirty = false;
  await habit.save();
}

// one incremental query per habit, history carries no owner field a collection group could filter on
Future<int> pullHabitHistory(
  FirebaseFirestore firestore,
  LocalDatabase db,
  String uid, {
  required String stateKey,
  required bool full,
  required void Function() ensureCurrent,
}) async {
  final state = db.syncStateForKey(stateKey);
  final cursor = full ? 0 : state.lastPullMs;
  var maxSeen = cursor;
  var readCount = 0;

  for (final habit in db.habits(includeDeleted: false).toList()) {
    Query<Map<String, dynamic>> query = firestore
        .collection('users')
        .doc(uid)
        .collection('habits')
        .doc(habit.id)
        .collection('history');
    if (cursor > 0) {
      query = query.where(
        'updatedAt',
        isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(cursor),
      );
    }

    final snapshot = await query.get(GetOptions(source: Source.server));
    ensureCurrent();
    readCount += snapshot.docs.length;
    for (final doc in snapshot.docs) {
      await applyRemoteHabitHistory(
        db,
        uid: uid,
        habitId: habit.id,
        dateKey: doc.id,
        data: doc.data(),
      );
      ensureCurrent();
      maxSeen = max(maxSeen, timestampToMs(doc.data()['updatedAt']));
    }
  }

  state.lastPullMs = max(state.lastPullMs, maxSeen);
  await db.putSyncState(state);
  return readCount;
}
