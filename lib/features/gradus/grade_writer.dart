import 'dart:io';

import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:hive/hive.dart';

import 'package:numer_app/core/data/course_storage.dart';
import 'package:numer_app/core/data/grade_entities.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/features/courses/courses.dart';

import 'course_work.dart';
import 'grades_overview.dart';
import 'hive_transcript_reader.dart';
import 'term.dart';

enum GradeSaved { done, stillSyncing, failed }

// the course a change is for, and the semester it gets when it has none
typedef GradeTarget = ({
  String uid,
  String courseId,
  String? currentSemesterId,
  String newSemesterName,
});

typedef _Grades = ({String? letter, List<LocalAssignment> work});

// the letter and the marked work of a course, kept in one record
class GradeWriter {
  const GradeWriter(this._reader);

  // fixed, so two devices that start offline end up with one semester
  static const _firstSemesterId = 'first_semester';

  final HiveTranscriptReader _reader;

  // null takes the letter away, the marked work of the course stays either way
  Future<GradeSaved> saveLetter(GradeTarget target, String? letter) {
    if (letter != null) _reader.scale.byLetter(letter);
    return _save(
      target,
      (_, record) => record == null && letter == null
          ? null
          : (letter: letter, work: record?.assignments ?? const []),
    );
  }

  // items with a known id replace the old ones, the rest are added at the end
  Future<GradeSaved> saveWork(
    GradeTarget target, {
    List<WorkItem> put = const [],
    Set<String> remove = const {},
  }) => _save(target, (course, record) {
    final changed = {for (final item in put) item.id: _toStored(item)};
    final before = record?.assignments ?? const <LocalAssignment>[];
    final next = [
      for (final stored in before)
        if (!remove.contains(stored.id)) changed.remove(stored.id) ?? stored,
      ...changed.values,
    ];
    // whatever the reader would leave out is refused instead of lost
    final expected = {
      ..._shownIds(course, before),
      for (final item in put) item.id,
    }..removeAll(remove);
    final shown = _shownIds(course, next);
    if (!shown.containsAll(expected)) throw const _Refused();
    return (letter: _letterAfter(course, record, next), work: next);
  });

  // the last mark completes the course and taking one back opens it again
  String? _letterAfter(
    Course course,
    LocalCourseGrade? record,
    List<LocalAssignment> next,
  ) {
    final letter = record?.gradeLetter;
    final marked = _finalLetter(course, next);
    final isOwnChoice =
        letter != null &&
        !openLetters.contains(letter) &&
        !_reader.scale.byLetter(letter).countsTowardGpa;
    if (isOwnChoice) return letter;
    if (marked != null) return marked;
    final wasMarked =
        _finalLetter(course, record?.assignments ?? const []) != null;
    return wasMarked && !openLetters.contains(letter) ? null : letter;
  }

  // null while something is still to come
  String? _finalLetter(Course course, List<LocalAssignment> work) {
    final read = _read(course, work);
    if (!isFullyMarked(workOf(read))) return null;
    return gradus.calculateCourseGrade(read, _reader.scale).grade?.letter;
  }

  Future<GradeSaved> _save(
    GradeTarget target,
    _Grades? Function(Course course, LocalCourseGrade? record) change,
  ) async {
    final (:uid, :courseId, :currentSemesterId, :newSemesterName) = target;
    if (GradeStorage.openUid != uid) return GradeSaved.failed;
    final course = CourseStorage.storedCourses()
        .where((course) => course.id == courseId)
        .firstOrNull;
    if (course == null || !_reader.accepts(course)) return GradeSaved.failed;

    final record = GradeStorage.courseGrades()
        .where((record) => record.id == courseId)
        .firstOrNull;
    if (record != null && _awaitsSemester(record)) {
      return GradeSaved.stillSyncing;
    }
    try {
      final next = change(course, record);
      if (next == null) return GradeSaved.done;
      final semesterId = record != null && _hasSemester(record.semesterId)
          ? record.semesterId
          : _semesterNamed(newSemesterName) ??
                currentSemesterId ??
                _firstSemesterId;
      if (!_hasSemester(semesterId)) {
        await GradeStorage.putSemester(
          id: semesterId,
          name: newSemesterName,
          position: 0,
        );
        if (GradeStorage.openUid != uid) return GradeSaved.failed;
      }
      await GradeStorage.putCourseGrade(
        courseId: courseId,
        semesterId: semesterId,
        gradeLetter: next.letter,
        assignments: next.work,
      );
      return GradeSaved.done;
    } on _Refused {
      return GradeSaved.failed;
    } on HiveError {
      return GradeSaved.failed;
    } on FileSystemException {
      return GradeSaved.failed;
    }
  }

  Set<String> _shownIds(Course course, List<LocalAssignment> work) => {
    for (final assignment in _read(course, work).assignments) assignment.id,
  };

  gradus.Course _read(Course course, List<LocalAssignment> work) =>
      _reader.readCourse(
        course,
        LocalCourseGrade(
          id: course.id,
          uid: '',
          updatedAtMs: 0,
          semesterId: _firstSemesterId,
          assignments: work,
        ),
      );

  LocalAssignment _toStored(WorkItem item) => LocalAssignment(
    id: item.id,
    name: item.name.trim(),
    weight: item.weight,
    maximumScore: item.maximum,
    earnedScore: item.score,
  );

  // a deleted semester leaves a tombstone, one without a trace has not been pulled yet
  bool _awaitsSemester(LocalCourseGrade record) =>
      record.semesterId.isNotEmpty &&
      LocalDatabase.instance.getSemesterById(record.semesterId) == null;

  // the semester of today may be prepared and still without courses
  String? _semesterNamed(String name) {
    final term = Term.parse(name);
    bool isSame(String other) => term == null
        ? other.trim().toLowerCase() == name.trim().toLowerCase()
        : Term.parse(other) == term;
    return GradeStorage.semesters()
        .where((semester) => isSame(semester.name))
        .firstOrNull
        ?.id;
  }

  bool _hasSemester(String id) =>
      GradeStorage.semesters().any((semester) => semester.id == id);
}

class _Refused implements Exception {
  const _Refused();
}
