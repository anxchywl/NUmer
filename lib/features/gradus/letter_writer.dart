import 'dart:io';

import 'package:hive/hive.dart';

import 'package:numer_app/core/data/course_storage.dart';
import 'package:numer_app/core/data/grade_entities.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/core/data/local_database.dart';

import 'hive_transcript_reader.dart';

enum LetterSaved { done, stillSyncing, failed }

// the final letter of a course, kept in the same record the calculator edits
class LetterWriter {
  const LetterWriter(this._reader);

  // fixed, so two devices that start offline end up with one semester
  static const _firstSemesterId = 'first_semester';

  final HiveTranscriptReader _reader;

  // null takes the letter away, the marked work of the course stays either way
  Future<LetterSaved> save({
    required String uid,
    required String courseId,
    required String? letter,
    required String? currentSemesterId,
    required String newSemesterName,
  }) async {
    if (GradeStorage.openUid != uid) return LetterSaved.failed;
    final course = CourseStorage.storedCourses()
        .where((course) => course.id == courseId)
        .firstOrNull;
    if (course == null || !_reader.accepts(course)) return LetterSaved.failed;
    if (letter != null) _reader.scale.byLetter(letter);

    final record = GradeStorage.courseGrades()
        .where((record) => record.id == courseId)
        .firstOrNull;
    if (record == null && letter == null) return LetterSaved.done;
    if (record != null && _awaitsSemester(record)) {
      return LetterSaved.stillSyncing;
    }
    final semesterId = record != null && _hasSemester(record.semesterId)
        ? record.semesterId
        : _semesterNamed(newSemesterName) ??
              currentSemesterId ??
              _firstSemesterId;
    try {
      if (!_hasSemester(semesterId)) {
        await GradeStorage.putSemester(
          id: semesterId,
          name: newSemesterName,
          position: 0,
        );
        if (GradeStorage.openUid != uid) return LetterSaved.failed;
      }
      await GradeStorage.putCourseGrade(
        courseId: courseId,
        semesterId: semesterId,
        gradeLetter: letter,
        assignments: record?.assignments ?? const <LocalAssignment>[],
      );
      return LetterSaved.done;
    } on HiveError {
      return LetterSaved.failed;
    } on FileSystemException {
      return LetterSaved.failed;
    }
  }

  // a deleted semester leaves a tombstone, one without a trace has not been pulled yet
  bool _awaitsSemester(LocalCourseGrade record) =>
      record.semesterId.isNotEmpty &&
      LocalDatabase.instance.getSemesterById(record.semesterId) == null;

  // the semester of today may be prepared and still without courses
  String? _semesterNamed(String name) => GradeStorage.semesters()
      .where(
        (semester) =>
            semester.name.trim().toLowerCase() == name.trim().toLowerCase(),
      )
      .firstOrNull
      ?.id;

  bool _hasSemester(String id) =>
      GradeStorage.semesters().any((semester) => semester.id == id);
}
