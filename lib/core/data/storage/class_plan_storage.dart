import 'dart:math';

import 'package:numer_app/core/data/entities/class_plan_entity.dart';
import 'package:numer_app/core/data/storage/local_database.dart';

abstract final class ClassPlanStorage {
  static final LocalDatabase _db = LocalDatabase.instance;

  static String? get openUid => _db.currentUid;

  static Stream<Object?> changes() => _db.classPlanChanges();

  static String choiceKey(String uid) => 'schedule_variant_v1_$uid';

  static Iterable<String> get ids => _db.classPlanIds;

  static String? picksOf(String id) {
    final plan = _db.getClassPlanById(id);
    return plan == null || plan.deleted ? null : plan.picksJson;
  }

  // null takes the whole plan away
  static Future<void> put(String id, String? picksJson) async {
    final uid = _db.currentUid;
    if (uid == null) throw StateError('Storage accessed without user');
    if (picksOf(id) == picksJson) return;
    final previous = _db.getClassPlanById(id);
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.putClassPlan(
      LocalClassPlan(
        id: id,
        uid: uid,
        updatedAtMs: max(now, (previous?.updatedAtMs ?? 0) + 1),
        picksJson: picksJson ?? '[]',
        deleted: picksJson == null,
      ),
    );
  }
}
