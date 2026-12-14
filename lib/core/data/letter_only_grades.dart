import 'package:numer_app/core/data/storage/local_database.dart';

const _key = 'letter_only_grades_v1';

// letters given before a grade record of the course was seen, its marked work may be elsewhere
abstract final class LetterOnlyGrades {
  static bool contains(LocalDatabase db, String courseId) =>
      _ids(db).contains(courseId);

  static Future<void> add(LocalDatabase db, String courseId) =>
      _write(db, {..._ids(db), courseId});

  static Future<void> remove(LocalDatabase db, String courseId) async {
    if (!contains(db, courseId)) return;
    await _write(db, _ids(db)..remove(courseId));
  }

  static Set<String> _ids(LocalDatabase db) {
    final stored = db.getMeta(_key);
    return stored is List ? stored.whereType<String>().toSet() : {};
  }

  static Future<void> _write(LocalDatabase db, Set<String> ids) =>
      db.putMeta(_key, ids.isEmpty ? null : ids.toList());
}
