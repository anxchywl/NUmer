import 'package:numer_app/core/data/storage/course_storage.dart';
import 'package:numer_app/core/data/entities/grade_entities.dart';
import 'package:numer_app/core/data/storage/grade_storage.dart';

import 'term.dart';

// semesters and the courses in them
abstract final class SemesterWriter {
  // the semester that already covers the term is returned as it is
  static Future<String> add(Term term, String name) async {
    final semesters = GradeStorage.semesters()
      ..sort((a, b) => b.position.compareTo(a.position));
    for (final semester in semesters) {
      if (Term.parse(semester.name) == term) return semester.id;
    }
    // the same on every device, so two offline ones do not add it twice
    final id = 'term_${term.year}_${term.season.name}';
    final older = semesters.indexWhere(
      (semester) =>
          Term.parse(semester.name)?.compareTo(term).isNegative ?? false,
    );
    final isOldest =
        older < 0 && semesters.any((s) => Term.parse(s.name) != null);
    final order = [for (final s in semesters) (id: s.id, name: s.name)]
      ..insert(isOldest ? semesters.length : (older < 0 ? 0 : older), (
        id: id,
        name: name,
      ));
    for (final (index, semester) in order.reversed.indexed) {
      await GradeStorage.putSemester(
        id: semester.id,
        name: semester.name,
        position: index + 1,
      );
    }
    return id;
  }

  // its marks and its letter go along
  static Future<void> move(String courseId, String semesterId) async {
    if (!GradeStorage.semesters().any((s) => s.id == semesterId)) return;
    final record = GradeStorage.courseGrades()
        .where((record) => record.id == courseId)
        .firstOrNull;
    if (record == null) return pin([courseId], semesterId);
    await GradeStorage.putCourseGrade(
      courseId: courseId,
      semesterId: semesterId,
      gradeLetter: record.gradeLetter,
      chosenLetter: record.chosenLetter,
      assignments: record.assignments,
    );
  }

  // courses without a record follow the current semester, this keeps them where they are
  static Future<void> pin(Iterable<String> courseIds, String semesterId) async {
    final records = {for (final r in GradeStorage.courseGrades()) r.id: r};
    final known = {for (final s in GradeStorage.semesters()) s.id};
    final courses = {for (final c in CourseStorage.storedCourses()) c.id};
    if (!known.contains(semesterId)) return;
    for (final id in courseIds) {
      if (!courses.contains(id) || records.containsKey(id)) continue;
      await GradeStorage.putCourseGrade(
        courseId: id,
        semesterId: semesterId,
        gradeLetter: null,
        assignments: const <LocalAssignment>[],
      );
    }
  }
}
