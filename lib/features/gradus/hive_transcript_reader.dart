import 'package:gradus_feature/gradus_feature.dart' as gradus;

import 'package:numer_app/core/data/entities/grade_entities.dart';
import 'package:numer_app/core/data/storage/grade_storage.dart';
import 'package:numer_app/features/courses/courses.dart';

import 'course_work.dart';
import 'grades_overview.dart';

// numer's course, grade and semester records as gradus understands them
class HiveTranscriptReader {
  const HiveTranscriptReader(this.scale);

  final gradus.GradeScale scale;

  gradus.Transcript read(Iterable<Course> known) {
    final semesters = [
      for (final s in GradeStorage.semesters())
        gradus.Semester(id: s.id, name: s.name, position: s.position),
    ];
    final semesterIds = {for (final s in semesters) s.id};
    final courses = {for (final c in known) c.id: c};
    return gradus.Transcript(
      semesters: semesters,
      courses: [
        for (final record in GradeStorage.courseGrades())
          if (courses[record.id] case final course?
              when semesterIds.contains(record.semesterId) && accepts(course))
            readCourse(course, record),
      ],
    );
  }

  // a course gradus would refuse is left out and its records stay as they are
  bool accepts(Course course) {
    final credits = course.credits;
    return course.name.trim().isNotEmpty &&
        credits != null &&
        credits > 0 &&
        credits <= gradus.Course.maximumCredits;
  }

  gradus.Course readCourse(Course course, LocalCourseGrade record) {
    gradus.Course build(
      List<gradus.Assignment> assignments, [
      gradus.Grade? grade,
    ]) => gradus.Course(
      id: course.id,
      semesterId: record.semesterId,
      title: course.name,
      credits: course.credits!,
      code: GradeStorage.courseCode(course.id) ?? '',
      grade: grade,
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
    return isAutomatic(record, workOf(result))
        ? result
        : build(result.assignments, _gradeFor(record.gradeLetter));
  }

  // older versions stored the letter of full marks, which nobody picked
  bool isAutomatic(LocalCourseGrade record, List<WorkItem> work) =>
      record.gradeLetter != record.chosenLetter &&
      (_gradeFor(record.gradeLetter)?.countsTowardGpa ?? false) &&
      isFullyMarked(work);

  gradus.Grade? _gradeFor(String? letter) {
    if (letter == null) return null;
    try {
      return scale.byLetter(letter);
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
}
