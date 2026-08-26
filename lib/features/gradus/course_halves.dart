import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// what a course opens on, its timer or its marks
enum CourseHalf { time, grades }

// the half every course was left on, kept on this device only
class CourseHalves {
  const CourseHalves(this._prefs);

  final SharedPreferences _prefs;

  String _key(String uid) => 'course_half_v1_$uid';

  CourseHalf? of(String uid, String courseId) =>
      CourseHalf.values.asNameMap()[_read(uid)[courseId]];

  Future<void> set(
    String uid,
    String courseId,
    CourseHalf half, {
    required Set<String> known,
  }) => _prefs.setString(
    _key(uid),
    jsonEncode({
      for (final MapEntry(:key, :value) in _read(uid).entries)
        if (known.contains(key)) key: value,
      courseId: half.name,
    }),
  );

  Map<String, Object?> _read(String uid) {
    final stored = _prefs.getString(_key(uid));
    if (stored == null) return const {};
    try {
      final decoded = jsonDecode(stored);
      return decoded is Map<String, Object?> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }
}
