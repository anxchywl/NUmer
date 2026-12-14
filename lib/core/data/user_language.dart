import 'dart:math';

import 'package:numer_app/core/data/storage/local_database.dart';

// the server writes nudges in it, true when it was another one before
Future<bool> saveUserLanguage(String uid, String language) async {
  final db = LocalDatabase.instance;
  if (db.currentUid != uid) return false;
  final doc = db.ensureUserDoc();
  if (doc.language == language) return false;
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;
  doc
    ..language = language
    ..dirty = true
    // strictly newer, so a push in flight can tell that the doc changed under it
    ..updatedAtMs = max(now, doc.updatedAtMs + 1);
  await db.putUser(doc);
  return true;
}
