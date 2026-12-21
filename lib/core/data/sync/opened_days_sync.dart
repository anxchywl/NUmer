import 'package:cloud_firestore/cloud_firestore.dart';

import '../storage/local_database.dart';
import 'sync_batches.dart';

const _prefix = 'openedDays-';

CollectionReference<Map<String, dynamic>> _meta(
  FirebaseFirestore firestore,
  String uid,
) => firestore.collection('users').doc(uid).collection('meta');

Future<void> pushOpenedDays(
  FirebaseFirestore firestore,
  LocalDatabase db,
  String uid, {
  required UnackedWrites unacked,
  required bool Function() isStale,
}) async {
  if (isStale()) return;
  final byYear = <int, List<int>>{};
  final sent = <int, int>{};
  final versions = <String, int>{};
  for (final MapEntry(key: day, value: version)
      in db.dirtyOpenedDays().entries) {
    final key = 'openedDay:$day';
    if (unacked.isKeyPending(key, version)) continue;
    (byYear[day ~/ 10000] ??= []).add(day);
    sent[day] = version;
    versions[key] = version;
  }
  if (sent.isEmpty) return;

  final batch = firestore.batch();
  final meta = _meta(firestore, uid);
  for (final MapEntry(key: year, value: days) in byYear.entries) {
    batch.set(
      meta.doc('$_prefix${year.toString().padLeft(4, '0')}'),
      {'days': FieldValue.arrayUnion(days)},
      SetOptions(merge: true),
    );
  }
  final commit = batch.commit();
  unacked.track(versions, commit);
  await commit.timeout(syncAckTimeout);
  if (!isStale()) await db.acknowledgeOpenedDays(uid, sent);
}

Future<int> pullOpenedDays(
  FirebaseFirestore firestore,
  LocalDatabase db,
  String uid, {
  required void Function() ensureCurrent,
}) async {
  ensureCurrent();
  final snapshot = await _meta(firestore, uid)
      .where(
        FieldPath.documentId,
        isGreaterThanOrEqualTo: _prefix,
        isLessThan: 'openedDays.',
      )
      .get(const GetOptions(source: Source.server));
  ensureCurrent();
  await db.mergeOpenedDays(
    uid,
    snapshot.docs.expand((doc) {
      final days = doc.data()['days'];
      return days is List ? days.whereType<int>() : const Iterable<int>.empty();
    }),
  );
  return snapshot.docs.length;
}
