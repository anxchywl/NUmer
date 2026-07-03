import 'package:flutter/foundation.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:intl/intl.dart';

const gradus.GradeScale gradusScale = gradus.FourPointScale();

@immutable
class CourseResult {
  const CourseResult({
    required this.id,
    required this.name,
    required this.code,
    required this.credits,
    this.letter,
    this.percent,
    this.points,
  });

  final String id;
  final String name;
  final String code;
  final double credits;
  final String? letter;

  // over marked work only, null while nothing is marked
  final double? percent;

  // null when the letter carries no weight in the gpa
  final double? points;

  @override
  bool operator ==(Object other) =>
      other is CourseResult &&
      other.id == id &&
      other.name == name &&
      other.code == code &&
      other.credits == credits &&
      other.letter == letter &&
      other.percent == percent &&
      other.points == points;

  @override
  int get hashCode =>
      Object.hash(id, name, code, credits, letter, percent, points);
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
  });

  // the figures are gradus's own, this only arranges them
  factory GradesOverview.of(
    gradus.Transcript transcript, {
    String? chosenSemesterId,
    double? target,
  }) {
    final semesters = [
      for (final semester in transcript.orderedSemesters)
        _semester(semester, transcript.coursesIn(semester.id)),
    ];
    final all = gradus.calculateGpa(transcript.courses, gradusScale);
    return GradesOverview(
      semesters: semesters,
      current:
          semesters.where((s) => s.id == chosenSemesterId).firstOrNull ??
          semesters.firstOrNull,
      cgpa: all.value,
      credits: all.attemptedCredits,
      target: target,
    );
  }

  static const GradesOverview empty = GradesOverview();

  // newest first
  final List<SemesterResult> semesters;
  final SemesterResult? current;
  final double? cgpa;
  final double credits;
  final double? target;

  @override
  bool operator ==(Object other) =>
      other is GradesOverview &&
      listEquals(other.semesters, semesters) &&
      other.current == current &&
      other.cgpa == cgpa &&
      other.credits == credits &&
      other.target == target;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(semesters), current, cgpa, credits, target);
}

SemesterResult _semester(
  gradus.Semester semester,
  List<gradus.Course> courses,
) {
  final result = gradus.calculateGpa(courses, gradusScale);
  return SemesterResult(
    id: semester.id,
    name: semester.name.trim(),
    gpa: result.value,
    credits: result.attemptedCredits,
    courses: [for (final course in courses) _course(course)],
  );
}

CourseResult _course(gradus.Course course) {
  final result = gradus.calculateCourseGrade(course, gradusScale);
  return CourseResult(
    id: course.id,
    name: course.title,
    code: course.code,
    credits: course.credits,
    letter: result.grade?.letter,
    percent: result.currentPercentage,
    points: result.weighsOnGpa ? result.grade!.qualityPoints : null,
  );
}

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
