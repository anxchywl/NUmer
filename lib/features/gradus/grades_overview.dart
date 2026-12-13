import 'package:flutter/foundation.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:intl/intl.dart';

import 'course_work.dart';
import 'term.dart';

const gradus.GradeScale gradusScale = _Scale();

// weighing leaves 89.99999999999999 of a 90, which is still an A-
class _Scale extends gradus.FourPointScale {
  const _Scale();

  @override
  gradus.Grade? forPercentage(double percentage) =>
      super.forPercentage((percentage * 1e6).round() / 1e6);
}

// an incomplete and a course in progress are still studied
const openLetters = {'I', 'IP'};

@immutable
class CourseResult {
  const CourseResult({
    required this.id,
    required this.name,
    required this.code,
    required this.credits,
    this.letter,
    this.points,
    this.isCompleted = false,
    this.isChosen = false,
    this.percentage,
    this.markedWeight = 0,
    this.work = const [],
    this.colorValue,
  });

  final String id;
  final String name;
  final String code;
  final double credits;
  final String? letter;

  // null when the letter carries no weight in the gpa
  final double? points;

  // the final letter was given or everything is marked, so it takes no more study time
  final bool isCompleted;

  // a letter was picked, one that comes from marked work alone was not
  final bool isChosen;

  // of the marked work alone, null without any
  final double? percentage;
  final double markedWeight;
  final List<WorkItem> work;

  bool get hasMarks => percentage != null;

  // a course completed without marks has its own button for it
  bool get canLoseLetter => isChosen && (work.isNotEmpty || !isCompleted);

  final int? colorValue;

  @override
  bool operator ==(Object other) =>
      other is CourseResult &&
      other.id == id &&
      other.name == name &&
      other.code == code &&
      other.credits == credits &&
      other.letter == letter &&
      other.points == points &&
      other.isCompleted == isCompleted &&
      other.isChosen == isChosen &&
      other.percentage == percentage &&
      other.markedWeight == markedWeight &&
      listEquals(other.work, work) &&
      other.colorValue == colorValue;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    code,
    credits,
    letter,
    points,
    isCompleted,
    isChosen,
    percentage,
    markedWeight,
    Object.hashAll(work),
    colorValue,
  );
}

@immutable
class SemesterResult {
  const SemesterResult({
    required this.id,
    required this.name,
    required this.gpa,
    required this.credits,
    required this.courses,
  });

  final String id;

  // empty for a semester carried over from a store without names
  final String name;
  final double? gpa;

  // attempted credits, the figure gradus prints beside the gpa
  final double credits;
  final List<CourseResult> courses;

  @override
  bool operator ==(Object other) =>
      other is SemesterResult &&
      other.id == id &&
      other.name == name &&
      other.gpa == gpa &&
      other.credits == credits &&
      listEquals(other.courses, courses);

  @override
  int get hashCode =>
      Object.hash(id, name, gpa, credits, Object.hashAll(courses));
}

@immutable
class GradesOverview {
  const GradesOverview({
    this.semesters = const [],
    this.current,
    this.cgpa,
    this.credits = 0,
    this.target,
    this.semesterIds = const {},
  });

  // the figures are gradus's own, this only arranges them
  factory GradesOverview.of(
    gradus.Transcript transcript, {
    double? target,
    Map<String, int> colors = const {},
    Map<String, String>? semesterIds,
  }) {
    final known = {for (final semester in transcript.semesters) semester.id};
    final placed = {
      for (final course in transcript.courses) course.id: course.semesterId,
      for (final MapEntry(:key, :value) in (semesterIds ?? const {}).entries)
        if (known.contains(value)) key: value,
    };
    final semesters = [
      for (final semester in transcript.orderedSemesters)
        _semester(semester, transcript.coursesIn(semester.id), colors),
    ];
    final all = _gpaOf(transcript.courses);
    return GradesOverview(
      semesters: semesters,
      current: _current(semesters, placed.values.toSet()),
      cgpa: all.value,
      credits: all.attemptedCredits,
      target: target,
      semesterIds: placed,
    );
  }

  static const GradesOverview empty = GradesOverview();

  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  // newest first
  final List<SemesterResult> semesters;
  final SemesterResult? current;
  final double? cgpa;
  final double credits;
  final double? target;

  // by course, also the ones the calculator leaves out for having no credits
  final Map<String, String> semesterIds;

  CourseResult? courseResult(String courseId) => semesters
      .expand((semester) => semester.courses)
      .where((course) => course.id == courseId)
      .firstOrNull;

  Set<String> get completedCourseIds => {
    for (final semester in semesters)
      for (final course in semester.courses)
        if (course.isCompleted) course.id,
  };

  // courses without a grade record belong to no semester and are not here
  Set<String> get courseIdsOutsideCurrentSemester => {
    for (final MapEntry(:key, :value) in semesterIds.entries)
      if (value != current?.id) key,
  };

  // a course without a record is studied now
  String? semesterOf(String courseId) => semesterIds[courseId] ?? current?.id;

  bool isIn(String semesterId, String courseId) =>
      semesterOf(courseId) == semesterId;

  @override
  bool operator ==(Object other) =>
      other is GradesOverview &&
      listEquals(other.semesters, semesters) &&
      other.current == current &&
      other.cgpa == cgpa &&
      other.credits == credits &&
      other.target == target &&
      mapEquals(other.semesterIds, semesterIds);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(semesters),
    current,
    cgpa,
    credits,
    target,
    semesterIds.length,
  );
}

// newest first, one that is only prepared waits for its time or its courses
SemesterResult? _current(List<SemesterResult> semesters, Set<String> used) {
  final today = Term.on(GradesOverview.clock());
  // a name somebody made up tells no time
  bool hasBegun(SemesterResult semester) =>
      (Term.parse(semester.name) ?? today).compareTo(today) <= 0;
  final begun = semesters.where(hasBegun);
  final candidates = begun.isEmpty ? semesters : begun;
  return candidates.where((s) => used.contains(s.id)).firstOrNull ??
      candidates.firstOrNull;
}

// marks count as final wherever they came from, a stored letter is not needed
bool _isCompleted(gradus.Course course) => switch (course.grade) {
  null => isFullyMarked(workOf(course)),
  final grade => !openLetters.contains(grade.letter),
};

// gradus lets marks win over a letter with points, a chosen one stands here
gradus.Course _graded(gradus.Course course) =>
    course.grade == null ? course : course.copyWith(assignments: const []);

gradus.GpaResult _gpaOf(List<gradus.Course> courses) =>
    gradus.calculateGpa(courses.map(_graded).toList(), gradusScale);

SemesterResult _semester(
  gradus.Semester semester,
  List<gradus.Course> courses,
  Map<String, int> colors,
) {
  final result = _gpaOf(courses);
  return SemesterResult(
    id: semester.id,
    name: semester.name.trim(),
    gpa: result.value,
    credits: result.attemptedCredits,
    courses: [for (final course in courses) _course(course, colors[course.id])],
  );
}

List<WorkItem> workOf(gradus.Course course) => [
  for (final assignment in course.assignments)
    WorkItem(
      id: assignment.id,
      name: assignment.name,
      weight: assignment.weight,
      maximum: assignment.maximumScore,
      score: assignment.earnedScore,
    ),
];

CourseResult _course(gradus.Course course, int? colorValue) {
  final marks = gradus.calculateCourseGrade(course, gradusScale);
  final result = gradus.calculateCourseGrade(_graded(course), gradusScale);
  return CourseResult(
    id: course.id,
    name: course.title,
    code: course.code,
    credits: course.credits,
    letter: result.grade?.letter,
    points: result.weighsOnGpa ? result.grade!.qualityPoints : null,
    isCompleted: _isCompleted(course),
    isChosen: course.grade != null,
    percentage: marks.currentPercentage,
    markedWeight: marks.gradedWeight,
    work: workOf(course),
    colorValue: colorValue,
  );
}

// from the best to the ones that carry no points
List<({String letter, double? points})> finalLetters() => [
  for (final grade in gradusScale.grades)
    (
      letter: grade.letter,
      points: grade.countsTowardGpa ? grade.qualityPoints : null,
    ),
];

// two gpas are compared as they are printed, so a shown gap always adds up
int gpaHundredths(double gpa) =>
    (double.parse(formatGpa('en', gpa)) * 100).round();

String gpaLetter(double gpa) => gradusScale.grades
    .where((grade) => grade.countsTowardGpa)
    .firstWhere(
      (grade) => gpaHundredths(gpa) >= gpaHundredths(grade.qualityPoints),
    )
    .letter;

// the format gradus prints a gpa in
String formatGpa(String locale, double gpa) =>
    NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 2,
    ).format(gpa);
