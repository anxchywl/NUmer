import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// what the grades change on this tab, nothing while the gpa module is hidden
class StudyGrades {
  const StudyGrades._(this.overview, this.earlier, {this.showsAll = false});

  static const none = StudyGrades._(null, {});

  factory StudyGrades.watch(
    BuildContext context,
    List<Course> courses, {
    required bool isVisible,
  }) {
    if (!isVisible) return none;
    final overview = context.watch<GradesStore>().overview(
      watchGradesUid(context),
    );
    final earlier = overview.courseIdsOutsideCurrentSemester;
    // a semester without courses of its own would leave an empty list
    final hidesAll = courses.every((course) => earlier.contains(course.id));
    return StudyGrades._(
      overview,
      hidesAll ? const {} : earlier,
      showsAll: hidesAll && earlier.isNotEmpty,
    );
  }

  final GradesOverview? overview;

  // courses of another semester than the current one
  final Set<String> earlier;

  // the current semester has none, so it shows the courses of every other one
  final bool showsAll;

  // a semester that is gone gives way to the current one
  SemesterResult? semester(String? id) =>
      overview?.semesters.where((semester) => semester.id == id).firstOrNull ??
      overview?.current;

  bool isCurrent(String? id) => semester(id)?.id == overview?.current?.id;

  bool includes(String? semesterId, String courseId) => isCurrent(semesterId)
      ? !earlier.contains(courseId)
      : overview!.isIn(semester(semesterId)!.id, courseId);

  // null where the figures are not of one semester
  String? scope(AppLocalizations l10n, String? semesterId) =>
      switch (semester(semesterId)) {
        final semester? when !(showsAll && isCurrent(semesterId)) =>
          semesterTitle(l10n, semester),
        _ => null,
      };

  Map<String, CourseMark> marks(AppLocalizations l10n) => {
    for (final semester in overview?.semesters ?? const <SemesterResult>[])
      for (final course in semester.courses)
        if (course.letter case final letter?)
          course.id: (
            letter: letter,
            points: pointsOf(l10n, course),
            isCompleted: course.isCompleted,
          ),
  };
}

// empty for a letter that carries no weight
String pointsOf(AppLocalizations l10n, CourseResult course) =>
    switch (course.points) {
      null => '',
      final points => formatGpa(l10n.localeName, points),
    };
