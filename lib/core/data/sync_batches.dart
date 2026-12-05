import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities.dart';

const _maxOperations = 450;

// a network that reports online without reaching the server never acknowledges
const syncAckTimeout = Duration(seconds: 30);

typedef _Flags = ({bool dirty, int updatedAtMs});

// resending unanswered records on every edit would queue thousands of writes behind a portal
class UnackedWrites {
  final _sent = <String, int>{};

  static String keyOf(SyncEntity item) => '${item.runtimeType}:${item.id}';

  bool isPending(SyncEntity item) =>
      isKeyPending(keyOf(item), item.updatedAtMs);

  bool isKeyPending(String key, int version) => _sent[key] == version;

  void clear() => _sent.clear();

  void track(Map<String, int> versions, Future<void> write) {
    _sent.addAll(versions);
    // answered either way, an unchanged record that is still dirty goes out once more
    void release() {
      versions.forEach((key, version) {
        if (_sent[key] == version) _sent.remove(key);
      });
    }

    write.then((_) => release(), onError: (Object _) => release());
  }
}

Future<void> pushInBatches<T extends SyncEntity>(
  FirebaseFirestore firestore,
  List<T> items,
  Future<void> Function(WriteBatch batch, T item) writer, {
  UnackedWrites? unacked,
  bool Function()? isStale,
}) async {
  final toSend = unacked == null
      ? items
      : [
          for (final item in items)
            if (!unacked.isPending(item)) item,
        ];
  var offset = 0;
  while (offset < toSend.length) {
    // the account that collected these records may be gone by the next slice
    if (isStale?.call() ?? false) return;
    final slice = toSend.sublist(
      offset,
      min(offset + _maxOperations, toSend.length),
    );
    final before = _flagsOf(slice);
    var sent = false;
    try {
      final batch = firestore.batch();
      for (final item in slice) {
        await writer(batch, item);
        if (isStale?.call() ?? false) return;
      }
      final after = _flagsOf(slice);
      // records stay dirty until the server acknowledges them, so sign-out keeps them
      _setFlags(slice, before);
      sent = true;
      final commit = batch.commit();
      unacked?.track({
        for (var i = 0; i < slice.length; i++)
          UnackedWrites.keyOf(slice[i]): before[i].updatedAtMs,
      }, commit);
      await commit.timeout(syncAckTimeout);
      _setFlags(slice, after, unlessEditedSince: before);
    } finally {
      if (!sent) _setFlags(slice, before);
    }
    offset += slice.length;
  }
}

List<_Flags> _flagsOf(List<SyncEntity> items) => [
  for (final item in items) (dirty: item.dirty, updatedAtMs: item.updatedAtMs),
];

void _setFlags(
  List<SyncEntity> items,
  List<_Flags> flags, {
  List<_Flags>? unlessEditedSince,
}) {
  for (var i = 0; i < items.length; i++) {
    // an edit made during the commit is newer than what was sent and stays dirty
    final since = unlessEditedSince?[i];
    if (since != null && items[i].updatedAtMs != since.updatedAtMs) continue;
    items[i]
      ..dirty = flags[i].dirty
      ..updatedAtMs = flags[i].updatedAtMs;
  }
}

Future<void> deleteRemoteHabitHistory(
  FirebaseFirestore firestore,
  String uid,
  String habitId,
) async {
  final historyRef = firestore
      .collection('users')
      .doc(uid)
      .collection('habits')
      .doc(habitId)
      .collection('history');

  const batchSize = 400;
  while (true) {
    final snapshot = await historyRef.limit(batchSize).get();
    if (snapshot.docs.isEmpty) break;
    final batch = firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit().timeout(syncAckTimeout);
    if (snapshot.docs.length < batchSize) break;
  }
}
