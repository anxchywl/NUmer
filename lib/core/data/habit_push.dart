import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/habit_remote.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/sync_batches.dart';

typedef PushChunk =
    Future<void> Function<T extends SyncEntity>(
      List<T> items,
      Future<void> Function(WriteBatch batch, T item) writer,
    );

Future<void> pushHabits(
  FirebaseFirestore firestore,
  LocalDatabase db,
  String uid,
  PushChunk push, {
  required bool Function() isStale,
}) async {
  final all = firestore.collection('users').doc(uid).collection('habits');

  final habits = db.dirtyHabits();
  await push<LocalHabit>(habits, (batch, habit) async {
    // a deleted habit stays as deleted for other devices, its history goes with it
    if (habit.deleted || habit.resetPending) {
      await deleteRemoteHabitHistory(firestore, uid, habit.id);
      if (isStale()) return;
      habit.resetPending = false;
    }
    batch.set(
      all.doc(habit.id),
      habitToRemote(habit, habitDaysTakenBack(db, habit)),
      SetOptions(merge: true),
    );
  });
  if (isStale()) return;
  await Future.wait([for (final habit in habits) db.putHabit(habit)]);
  if (isStale()) return;

  final history = await _historyToPush(db);
  if (isStale()) return;
  await push<LocalHabitHistory>(history, (batch, entry) async {
    batch.set(
      all.doc(entry.habitId).collection('history').doc(entry.dateKey),
      {
        'ts': Timestamp.fromMillisecondsSinceEpoch(entry.completedAtMs),
        'updatedAt': FieldValue.serverTimestamp(),
        'v': entry.value,
        'm': entry.manualValue,
        'ver': entry.version, // version for optimistic locking
        'deleted': entry.deleted,
      },
      SetOptions(merge: true),
    );
  });
  if (isStale()) return;
  await Future.wait([for (final entry in history) db.putHabitHistory(entry)]);
}

// entries of a deleted habit went with its history on the server, sending them would bring it back
Future<List<LocalHabitHistory>> _historyToPush(LocalDatabase db) async {
  final toPush = <LocalHabitHistory>[];
  for (final entry in db.dirtyHabitHistory()) {
    final habit = db.getHabitById(entry.habitId);
    if (habit == null || !habit.deleted || habit.dirty) {
      toPush.add(entry);
      continue;
    }
    entry.dirty = false;
    await db.putHabitHistory(entry);
  }
  return toPush;
}
