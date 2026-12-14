import 'dart:math';

import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/user_sync.dart';

Future<void> saveTermsAcceptance(String uid, int version) async {
  final db = LocalDatabase.instance;
  // an answer given on one account's screen must not land on the next one
  if (db.currentUid != uid) return;
  final doc = db.ensureUserDoc();
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;
  doc
    ..termsVersion = version
    ..termsAcceptedAtMs = now
    ..dirty = true
    // strictly newer, so a push in flight can tell that the doc changed under it
    ..updatedAtMs = max(now, doc.updatedAtMs + 1);
  await db.putMeta(termsStampPendingMetaKey, true);
  await db.putUser(doc);
}

// zero when this device holds no acceptance for the account
int localTermsVersion(String uid) {
  final db = LocalDatabase.instance;
  if (db.currentUid != uid) return 0;
  return db.userDocOrNull?.termsVersion ?? 0;
}
