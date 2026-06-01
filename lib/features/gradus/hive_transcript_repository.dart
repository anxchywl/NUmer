import 'package:flutter/foundation.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:hive/hive.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/grade_entities.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/features/courses/courses.dart';

const int _newCourseColor = 0xFF3B82F6;

final class TranscriptWriteException implements Exception {
  const TranscriptWriteException(this.cause);

  final HiveError cause;
}

// the gradus transcript kept in numer's own course, grade and semester records
class HiveTranscriptRepository implements gradus.TranscriptRepository {
  HiveTranscriptRepository({
    required AppState appState,
    gradus.GradeScale scale = const gradus.FourPointScale(),
  }) : _appState = appState,
       _scale = scale;

  final AppState _appState;
  final gradus.GradeScale _scale;

  // what storage holds, as far as gradus knows it
  gradus.Transcript _current = gradus.Transcript.empty;

  @override
  Future<gradus.Transcript> load() async {
    final semesters = [
      for (final s in GradeStorage.semesters())
        gradus.Semester(id: s.id, name: s.name, position: s.position),
    ];
    final semesterIds = {for (final s in semesters) s.id};
    final courses = {for (final c in _appState.courses) c.id: c};
    return _current = gradus.Transcript(
      semesters: semesters,
      courses: [
        for (final record in GradeStorage.courseGrades())
          if (courses[record.id] case final course?
              when semesterIds.contains(record.semesterId) && _fits(course))
            _toGradus(course, record),
      ],
    );
  }

  // a course gradus would refuse is left out and its records stay as they are
  bool _fits(Course course) {
    final credits = course.credits;
    return course.name.trim().isNotEmpty &&
        credits != null &&
        credits > 0 &&
        credits <= gradus.Course.maximumCredits;
  }

  gradus.Course _toGradus(Course course, LocalCourseGrade record) {
    gradus.Course build(List<gradus.Assignment> assignments) => gradus.Course(
      id: course.id,
      semesterId: record.semesterId,
      title: course.name,
      credits: course.credits!,
      code: GradeStorage.courseCode(course.id) ?? '',
      grade: _gradeFor(record.gradeLetter),
      assignments: assignments,
    );

    var result = build(const []);
    for (final stored in record.assignments) {
      final assignment = _assignment(course.id, stored);
      if (assignment == null) continue;
      try {
        result = build([...result.assignments, assignment]);
      } on gradus.InvalidCourseFailure {
        // gradus owns the weight budget, whatever would break it is dropped
        continue;
      }
    }
    return result;
  }

  gradus.Grade? _gradeFor(String? letter) {
    if (letter == null) return null;
    try {
      return _scale.byLetter(letter);
    } on gradus.UnknownGradeFailure {
      return null;
    }
  }

  gradus.Assignment? _assignment(String courseId, LocalAssignment stored) {
    try {
      return gradus.Assignment(
        id: stored.id,
        courseId: courseId,
        name: stored.name,
        weight: stored.weight,
        maximumScore: stored.maximumScore,
        earnedScore: stored.earnedScore,
      );
    } on gradus.InvalidAssignmentFailure {
      return null;
    }
  }

  @override
  Future<void> save(gradus.Transcript transcript) async {
    try {
      await _writeChanges(transcript);
    } on HiveError catch (error) {
      // gradus rolls an edit back only for an exception, and hive throws errors
      throw TranscriptWriteException(error);
    }
    _current = transcript;
  }

  // semesters go in before the courses that name them and come out after
  Future<void> _writeChanges(gradus.Transcript transcript) async {
    await _putSemesters(transcript);
    final before = {for (final c in _current.courses) c.id: c};
    for (final course in transcript.courses) {
      if (!before.containsKey(course.id)) await _addCourse(course);
    }
    for (final course in transcript.courses) {
      final previous = before[course.id];
      if (previous != null) await _updateCourse(previous, course);
    }
    final kept = {for (final c in transcript.courses) c.id};
    for (final id in before.keys) {
      if (!kept.contains(id)) await GradeStorage.deleteCourseGrade(id);
    }
    await _deleteSemesters(transcript);
  }

  Future<void> _putSemesters(gradus.Transcript next) async {
    final before = {for (final s in _current.semesters) s.id: s};
    for (final semester in next.semesters) {
      final previous = before[semester.id];
      if (previous != null &&
          previous.name == semester.name &&
          previous.position == semester.position) {
        continue;
      }
      await GradeStorage.putSemester(
        id: semester.id,
        name: semester.name,
        position: semester.position,
      );
    }
  }

  Future<void> _deleteSemesters(gradus.Transcript next) async {
    final kept = {for (final s in next.semesters) s.id};
    for (final semester in _current.semesters) {
      if (!kept.contains(semester.id)) {
        await GradeStorage.deleteSemester(semester.id);
      }
    }
  }

  // a course added here has no timetable and stays off the group leaderboards
  Future<void> _addCourse(gradus.Course course) async {
    final added = Course(
      id: course.id,
      name: course.title,
      day: '',
      start: '',
      end: '',
      colorValue: _newCourseColor,
      credits: course.credits,
      hiddenFromLeaderboard: true,
    );
    // a failed add still leaves the course listed, adding it again would double it
    if (_appState.courses.any((c) => c.id == course.id)) {
      await _appState.updateCourse(added);
    } else {
      await _appState.addCourse(added);
    }
    await _putCode(course);
    await _putGrade(course);
  }

  Future<void> _updateCourse(gradus.Course previous, gradus.Course next) async {
    if (previous.title != next.title || previous.credits != next.credits) {
      for (final existing in _appState.courses) {
        if (existing.id != next.id) continue;
        await _appState.updateCourse(
          existing.copyWith(name: next.title, credits: next.credits),
        );
        break;
      }
    }
    if (previous.code != next.code) await _putCode(next);
    if (previous.semesterId != next.semesterId ||
        previous.grade?.letter != next.grade?.letter ||
        !_sameAssignments(previous.assignments, next.assignments)) {
      await _putGrade(next);
    }
  }

  Future<void> _putCode(gradus.Course course) => GradeStorage.setCourseCode(
    course.id,
    course.code.isEmpty ? null : course.code,
  );

  Future<void> _putGrade(gradus.Course course) => GradeStorage.putCourseGrade(
    courseId: course.id,
    semesterId: course.semesterId,
    gradeLetter: course.grade?.letter,
    assignments: [
      for (final a in course.assignments)
        LocalAssignment(
          id: a.id,
          name: a.name,
          weight: a.weight,
          maximumScore: a.maximumScore,
          earnedScore: a.earnedScore,
        ),
    ],
  );

  bool _sameAssignments(List<gradus.Assignment> a, List<gradus.Assignment> b) =>
      listEquals(
        [for (final x in a) _fields(x)],
        [for (final x in b) _fields(x)],
      );

  (String, String, double, double, double?) _fields(gradus.Assignment a) =>
      (a.id, a.name, a.weight, a.maximumScore, a.earnedScore);
}
