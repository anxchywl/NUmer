import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/study_sync.dart';

// pages through one collection from its cursor, ensureCurrent throws once the account changed
Future<int> pullCollection(
  FirebaseFirestore firestore,
  LocalDatabase db,
  String uid, {
  required String collection,
  required String stateKey,
  required Future<void> Function(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  )
  mapper,
  required bool full,
  required void Function() ensureCurrent,
  int limit = 200,
}) async {
  final state = db.syncStateForKey(stateKey);
  final cursor = full ? 0 : state.lastPullMs;

  Query<Map<String, dynamic>> baseQuery = firestore
      .collection('users')
      .doc(uid)
      .collection(collection);
  if (cursor > 0) {
    baseQuery = baseQuery.where(
      'updatedAt',
      isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(cursor),
    );
  }
  baseQuery = baseQuery.orderBy('updatedAt');

  var pageQuery = baseQuery;
  var maxSeen = cursor;
  var readCount = 0;

  while (true) {
    final snapshot = await pageQuery
        .limit(limit)
        .get(GetOptions(source: Source.server));
    // a page that lands after an account switch belongs to the old account
    ensureCurrent();
    if (snapshot.docs.isEmpty) break;
    readCount += snapshot.docs.length;
    for (final doc in snapshot.docs) {
      await mapper(doc);
      ensureCurrent();
      maxSeen = max(maxSeen, timestampToMs(doc.data()['updatedAt']));
    }
    if (snapshot.docs.length < limit) break;
    pageQuery = baseQuery.startAfterDocument(snapshot.docs.last);
  }

  state.lastPullMs = max(state.lastPullMs, maxSeen);
  await db.putSyncState(state);
  return readCount;
}
