import 'package:flutter/foundation.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;

import 'grades_overview.dart';

enum GradeNeedKind { nothingLeft, safe, keep, pass, outOfReach }

@immutable
class GradeNeed {
  const GradeNeed(this.kind, {this.letter = '', this.percent = 0, this.on});

  final GradeNeedKind kind;
  final String letter;
  final int percent;

  // the one piece of work left, null when several are or weight is unassigned
  final String? on;
}

const int _wholeGrade = 10000;

int hundredths(double value) => (value * 100).round();

// what the ungraded part must bring, null while the letter needs no upkeep
GradeNeed? gradeNeed(CourseResult course) {
  final letter = course.letter;
  if (letter == null || course.percent == null || course.isChosen) return null;
  final graded = [
    for (final work in course.work)
      if (work.score != null) work,
  ];
  final left = _wholeGrade - _weightOf(graded);
  if (left <= 0) return const GradeNeed(GradeNeedKind.nothingLeft);

  final now = gradusScale.byLetter(letter);
  final fails = now.qualityPoints == 0;
  final goal = fails ? _lowestPass : now;
  final percent = _lowestPercent(course, graded, left / 100, goal);
  if (percent == null) return const GradeNeed(GradeNeedKind.outOfReach);
  if (percent == 0) return GradeNeed(GradeNeedKind.safe, letter: letter);
  return GradeNeed(
    fails ? GradeNeedKind.pass : GradeNeedKind.keep,
    letter: goal.letter,
    percent: percent,
    on: _onlyOneLeft(course),
  );
}

gradus.Grade get _lowestPass => gradusScale.bands
    .map((band) => band.grade)
    .where((grade) => grade.qualityPoints > 0)
    .reduce((a, b) => a.qualityPoints < b.qualityPoints ? a : b);

int _weightOf(Iterable<CourseWork> work) =>
    work.fold(0, (sum, one) => sum + hundredths(one.weight));

String? _onlyOneLeft(CourseResult course) {
  final open = course.work.where((work) => work.score == null);
  final isAssigned = _weightOf(course.work) >= _wholeGrade;
  return isAssigned && open.length == 1 ? open.first.name : null;
}

// tried out on gradus itself, so the promise and the letter cannot disagree
int? _lowestPercent(
  CourseResult course,
  List<CourseWork> graded,
  double left,
  gradus.Grade goal,
) {
  gradus.Assignment marked(String id, double weight, double of, double score) =>
      gradus.Assignment(
        id: id,
        courseId: course.id,
        name: id,
        weight: weight,
        maximumScore: of,
        earnedScore: score,
      );
  final done = [
    for (final (i, work) in graded.indexed)
      marked('$i', work.weight, work.outOf, work.score!),
  ];
  for (var percent = 0; percent <= 100; percent++) {
    final reached = gradus
        .calculateCourseGrade(
          gradus.Course(
            id: course.id,
            semesterId: course.id,
            title: course.name,
            credits: course.credits,
            assignments: [
              ...done,
              marked('left', left, 100, percent.toDouble()),
            ],
          ),
          gradusScale,
        )
        .grade;
    if (reached != null && reached.qualityPoints >= goal.qualityPoints) {
      return percent;
    }
  }
  return null;
}
