import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/entities/habit_category_entity.dart';
import 'package:numer_app/core/data/sync/habit_remote.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/sync_batches.dart';

typedef PushChunk =
    Future<void> Function<T extends SyncEntity>(
      List<T> items,
      Future<void> Function(WriteBatch batch, T item) writer, {
      Future<void> Function(T item)? onMissing,
    });

Future<void> pushHabits(
  FirebaseFirestore firestore,
  LocalDatabase db,
  String uid,
  PushChunk push, {
  required bool Function() isStale,
}) async {
  final user = firestore.collection('users').doc(uid);
  final categories = db.dirtyHabitCategories();
  await push<LocalHabitCategory>(
    categories,
    (batch, category) async => batch.set(
      user.collection('habit_categories').doc(category.id),
      habitCategoryToRemote(category),
      SetOptions(merge: true),
    ),
  );
  if (isStale()) return;
  await Future.wait(categories.map(db.putHabitCategory));
  if (isStale()) return;

  final all = user.collection('habits');

  final habits = db.dirtyHabits();
  await push<LocalHabit>(
    habits,
    (batch, habit) async {
      // a deleted habit stays as deleted for other devices, its history goes with it
      if (habit.deleted || habit.resetPending) {
        await deleteRemoteHabitHistory(firestore, uid, habit.id);
        if (isStale()) return;
        habit.resetPending = false;
      }
      final to = all.doc(habit.id);
      final takenBack = habitDaysTakenBack(db, habit);
      if (habit.syncedJson == null) {
        final whole = habitToRemote(habit, takenBack);
        return batch.set(to, whole, SetOptions(merge: true));
      }
      final (:update, :synced) = habitChanges(habit, takenBack);
      batch.update(to, update);
      habit.syncedJson = synced;
      // kept before it is sent, the app may be gone when the server answers
      await db.putHabit(habit);
    },
    // 1.0.3 removes the document of a deleted habit, a part of one would be no habit
    onMissing: (habit) async => habit.syncedJson = null,
  );
  if (isStale()) return;
  for (final habit in habits) {
    if (!habit.dirty) habit.syncedJson = habitSynced(habit);
  }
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
