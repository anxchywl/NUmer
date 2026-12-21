import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities/class_plan_entity.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/study_sync.dart';

Map<String, dynamic> classPlanToRemote(LocalClassPlan plan) => {
  'picks': plan.picksJson,
  'deleted': plan.deleted,
  'updatedAt': FieldValue.serverTimestamp(),
};

Future<void> applyRemoteClassPlan(
  LocalDatabase db, {
  required String uid,
  required String id,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  final known = db.getClassPlanById(id);
  if (known != null &&
      !await takesRemote(db, known, 'class_plans', updatedAt)) {
    return;
  }
  if (db.currentUid != uid || !identical(db.getClassPlanById(id), known)) {
    return;
  }
  await db.putClassPlan(
    LocalClassPlan(
      id: id,
      uid: uid,
      updatedAtMs: updatedAt,
      picksJson: data['picks'] as String? ?? known?.picksJson ?? '[]',
      dirty: false,
      deleted: data['deleted'] == true,
    ),
  );
}
