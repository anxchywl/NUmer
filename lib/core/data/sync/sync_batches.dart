import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities/entities.dart';

const _maxOperations = 450;

// a network that reports online without reaching the server never acknowledges
const syncAckTimeout = Duration(seconds: 30);

extension BatchSetter on DocumentReference<Map<String, dynamic>> {
  Future<void> Function(WriteBatch, T) setter<T extends SyncEntity>(
    String path,
    Map<String, dynamic> Function(T) toRemote,
  ) =>
      (batch, item) async => batch.set(
        collection(path).doc(item.id),
        toRemote(item),
        SetOptions(merge: true),
      );
}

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

// the server refuses these for the record itself, sending it again unchanged cannot help
bool isRejection(Object error) =>
    error is FirebaseException &&
    (error.code == 'permission-denied' || error.code == 'invalid-argument');

// an update names a document the server does not have
bool _isMissing(FirebaseException error) => error.code == 'not-found';

const _transient = {'unavailable', 'deadline-exceeded', 'aborted'};

// a refused account or a failed push still pulls, so copies from other devices arrive
Future<Object?> pushFailureOf(Future<void> Function() push) async {
  try {
    await push();
  } on SyncAccountRefused catch (error) {
    return error;
  } on FirebaseException catch (error) {
    if (!_transient.contains(error.code)) rethrow;
    return error;
  } on TimeoutException catch (error) {
    return error;
  }
  return null;
}

// the account, not a record, was refused, so the push stops and nothing is parked
class SyncAccountRefused implements Exception {
  const SyncAccountRefused(this.code);

  final String code;

  @override
  String toString() => 'SyncAccountRefused ($code)';
}

// what one push run has learned, so a refused record can be told apart from a refused account
class PushRun {
  PushRun({this.skipsRefusals = false});

  // single writes refused before anything went through, beyond which the account is refused
  static const probes = 3;

  // the push at sign-out keeps going past a refusal and leaves the record as it is
  final bool skipsRefusals;
  bool accepted = false;
  final _held = <Future<void> Function()>[];

  Future<void> accept() async {
    accepted = true;
    await settle();
  }

  // refusals seen while nothing went through wait, a refused account leaves them unparked;
  // a record parked before was refused on its own already and is parked again
  Future<void> refuse(
    Future<void> Function() park,
    String code, {
    bool parkedBefore = false,
  }) async {
    if (accepted || skipsRefusals || parkedBefore) return park();
    _held.add(park);
    if (_held.length >= probes) throw SyncAccountRefused(code);
  }

  // the push ended with fewer refusals than probes, so they were the records' own
  Future<void> settle() async {
    final held = [..._held];
    _held.clear();
    for (final park in held) {
      await park();
    }
  }
}

// the only place that marks a record clean, once the server has answered for it; a refused
// record is always parked, never a reason to stop the push
Future<void> pushInBatches<T extends SyncEntity>(
  FirebaseFirestore firestore,
  List<T> items,
  Future<void> Function(WriteBatch batch, T item) writer, {
  UnackedWrites? unacked,
  bool Function()? isStale,
  bool Function(T item)? skip,
  bool Function(T item)? wasParked,
  Future<void> Function(T item, FirebaseException error, int sent)? onRejected,
  // makes the writer send the whole record, which is then tried once more
  Future<void> Function(T item)? onMissing,
  PushRun? run,
}) async {
  bool stale() => isStale?.call() ?? false;
  final toSend = [
    for (final item in items)
      if (!(unacked?.isPending(item) ?? false) && !(skip?.call(item) ?? false))
        item,
  ];
  Future<void> send(List<T> slice) async {
    await _commit(firestore, slice, writer, unacked: unacked, isStale: stale);
    await run?.accept();
  }

  Future<void> sendOne(T item) async {
    try {
      await send([item]);
    } on FirebaseException catch (error) {
      if (onMissing == null || !_isMissing(error) || stale()) rethrow;
      await onMissing(item);
      await send([item]);
    }
  }

  var offset = 0;
  while (offset < toSend.length) {
    // the account that collected these records may be gone by the next slice
    if (stale()) return;
    final slice = toSend.sublist(
      offset,
      min(offset + _maxOperations, toSend.length),
    );
    offset += slice.length;
    try {
      await send(slice);
    } on FirebaseException catch (error) {
      final isKnown =
          isRejection(error) || (onMissing != null && _isMissing(error));
      if (onRejected == null || !isKnown) rethrow;
      // a batch is refused as a whole, one at a time finds the record the server rejects
      for (final item in slice) {
        if (stale()) return;
        // an edit made while the write was out is not what the server refused
        final sent = item.updatedAtMs;
        try {
          await sendOne(item);
        } on FirebaseException catch (error) {
          if (!isRejection(error)) rethrow;
          if (stale()) return;
          Future<void> park() => onRejected(item, error, sent);
          await (run == null
              ? park()
              : run.refuse(
                  park,
                  error.code,
                  parkedBefore: wasParked?.call(item) ?? false,
                ));
        }
      }
    }
  }
}

Future<void> _commit<T extends SyncEntity>(
  FirebaseFirestore firestore,
  List<T> slice,
  Future<void> Function(WriteBatch batch, T item) writer, {
  required UnackedWrites? unacked,
  required bool Function() isStale,
}) async {
  final sent = [for (final item in slice) item.updatedAtMs];
  final batch = firestore.batch();
  for (final item in slice) {
    await writer(batch, item);
    if (isStale()) return;
  }
  final commit = batch.commit();
  unacked?.track({
    for (var i = 0; i < slice.length; i++)
      UnackedWrites.keyOf(slice[i]): sent[i],
  }, commit);
  await commit.timeout(syncAckTimeout);
  for (var i = 0; i < slice.length; i++) {
    // an edit made during the commit is newer than what was sent and stays dirty
    if (slice[i].updatedAtMs == sent[i]) slice[i].dirty = false;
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
