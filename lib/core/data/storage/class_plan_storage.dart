import 'package:numer_app/core/data/entities/class_plan_entity.dart';
import 'package:numer_app/core/data/storage/local_database.dart';

abstract final class ClassPlanStorage {
  static final LocalDatabase _db = LocalDatabase.instance;

  static String? get openUid => _db.currentUid;

  static Stream<Object?> changes() => _db.classPlanChanges();

  // null when nothing is chosen for the term
  static String? picksOf(String termId) {
    final plan = _db.getClassPlanById(termId);
    return plan == null || plan.deleted ? null : plan.picksJson;
  }

  // null takes the whole plan away
  static Future<void> put(String termId, String? picksJson) async {
    final uid = _db.currentUid;
    if (uid == null) throw StateError('Storage accessed without user');
    if (picksOf(termId) == picksJson) return;
    await _db.putClassPlan(
      LocalClassPlan(
        id: termId,
        uid: uid,
        updatedAtMs: DateTime.now().toUtc().millisecondsSinceEpoch,
        picksJson: picksJson ?? '[]',
        deleted: picksJson == null,
      ),
    );
  }
}
