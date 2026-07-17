import 'package:flutter/foundation.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:hive/hive.dart';

import 'package:numer_app/core/data/course_storage.dart';
import 'package:numer_app/core/data/grade_entities.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/core/data/local_database.dart';

import 'grades_overview.dart';
import 'hive_transcript_reader.dart';

// whose course is written and where it goes when it is in no semester yet
@immutable
class GradePlace {
  const GradePlace({
    required this.uid,
    required this.courseId,
    required this.currentSemesterId,
    required this.newSemesterName,
  });

  final String uid;
  final String courseId;
  final String? currentSemesterId;
  final String newSemesterName;
}

// single edits of grade records, checked by the rules of gradus before a write
class GradeWriter {
  const GradeWriter(this._reader);

  // fixed, so two devices that start offline end up with one semester
  static const _firstSemesterId = 'first_semester';

  final HiveTranscriptReader _reader;

  Future<bool> saveWork(GradePlace place, CourseWork work, {int? at}) =>
      _edit(place, (before) {
        final list = [...before.work];
        final index = list.indexWhere((other) => other.id == work.id);
        if (index >= 0) {
          list[index] = work;
        } else {
          list.insert((at ?? list.length).clamp(0, list.length), work);
        }
        return (letter: before.letter, work: list);
      });

  Future<bool> setLetter(GradePlace place, String? letter) =>
      _edit(place, (before) {
        if (letter != null) _reader.scale.byLetter(letter);
        return (letter: letter, work: before.work);
      });

  Future<bool> deleteWork(String uid, String courseId, String workId) async {
    if (GradeStorage.openUid != uid) return false;
    final record = _recordOf(courseId);
    if (record == null || !record.assignments.any((a) => a.id == workId)) {
      return false;
    }
    // the undo could not be written either
    if (_awaitsSemester(record)) return false;
    return _put(
      record,
      assignments: [
        for (final work in record.assignments)
          if (work.id != workId) work,
      ],
    );
  }

  Future<bool> putInSemester(
    String uid,
    String courseId,
    String semesterId,
  ) async {
    if (GradeStorage.openUid != uid || !_hasSemester(semesterId)) return false;
    final course = CourseStorage.storedCourses()
        .where((course) => course.id == courseId)
        .firstOrNull;
    if (course == null || !_reader.accepts(course)) return false;
    return _put(
      _recordOf(courseId) ?? _newRecord(uid, courseId),
      semesterId: semesterId,
    );
  }

  Future<bool> _edit(
    GradePlace place,
    ({String? letter, List<CourseWork> work}) Function(
      ({String? letter, List<CourseWork> work}) before,
    )
    change,
  ) async {
    if (GradeStorage.openUid != place.uid) return false;
    final course = CourseStorage.storedCourses()
        .where((course) => course.id == place.courseId)
        .firstOrNull;
    if (course == null || !_reader.accepts(course)) return false;
    final record =
        _recordOf(place.courseId) ?? _newRecord(place.uid, place.courseId);
    if (_awaitsSemester(record)) return false;
    final semesterId = _hasSemester(record.semesterId)
        ? record.semesterId
        : place.currentSemesterId ?? _firstSemesterId;
    record.semesterId = semesterId;

    final known = _reader.readCourse(course, record);
    try {
      final next = change((
        letter: record.gradeLetter,
        work: [for (final a in known.assignments) _fromGradus(a)],
      ));
      // the constructor holds every rule about weights and scores
      known.copyWith(
        assignments: [
          for (final work in next.work) _toGradus(place.courseId, work),
        ],
      );
      if (!_hasSemester(semesterId)) {
        await _addSemester(semesterId, place.newSemesterName);
        if (GradeStorage.openUid != place.uid) return false;
      }
      record.gradeLetter = next.letter;
      return _put(
        record,
        assignments: [
          for (final work in next.work) _toLocal(work),
          ..._refused(record, known),
        ],
      );
    } on gradus.GradusFailure {
      return false;
    } on HiveError {
      return false;
    }
  }

  // work gradus cannot show stays in the record, last so it displaces nothing
  List<LocalAssignment> _refused(LocalCourseGrade record, gradus.Course known) {
    final shown = {for (final work in known.assignments) work.id};
    return [
      for (final work in record.assignments)
        if (!shown.remove(work.id)) work,
    ];
  }

  Future<bool> _put(
    LocalCourseGrade record, {
    String? semesterId,
    List<LocalAssignment>? assignments,
  }) async {
    try {
      await GradeStorage.putCourseGrade(
        courseId: record.id,
        semesterId: semesterId ?? record.semesterId,
        gradeLetter: record.gradeLetter,
        assignments: assignments ?? record.assignments,
      );
      return true;
    } on HiveError {
      return false;
    }
  }

  Future<void> _addSemester(String id, String name) =>
      GradeStorage.putSemester(id: id, name: name, position: 0);

  bool awaitsSemester(String uid, String courseId) {
    if (GradeStorage.openUid != uid) return false;
    final record = _recordOf(courseId);
    return record != null && _awaitsSemester(record);
  }

  // a deleted semester leaves a tombstone, one without a trace has not been pulled yet
  bool _awaitsSemester(LocalCourseGrade record) =>
      record.semesterId.isNotEmpty &&
      LocalDatabase.instance.getSemesterById(record.semesterId) == null;

  bool _hasSemester(String id) => GradeStorage.semesters().any(
    (semester) => semester.id == id && !semester.deleted,
  );

  LocalCourseGrade? _recordOf(String courseId) => GradeStorage.courseGrades()
      .where((record) => record.id == courseId)
      .firstOrNull;

  LocalCourseGrade _newRecord(String uid, String courseId) => LocalCourseGrade(
    id: courseId,
    uid: uid,
    updatedAtMs: 0,
    semesterId: '',
    assignments: [],
  );

  CourseWork _fromGradus(gradus.Assignment work) => CourseWork(
    id: work.id,
    name: work.name,
    weight: work.weight,
    outOf: work.maximumScore,
    score: work.earnedScore,
  );

  gradus.Assignment _toGradus(String courseId, CourseWork work) =>
      gradus.Assignment(
        id: work.id,
        courseId: courseId,
        name: work.name,
        weight: work.weight,
        maximumScore: work.outOf,
        earnedScore: work.score,
      );

  LocalAssignment _toLocal(CourseWork work) => LocalAssignment(
    id: work.id,
    name: work.name,
    weight: work.weight,
    maximumScore: work.outOf,
    earnedScore: work.score,
  );
}
