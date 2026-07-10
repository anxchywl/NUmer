import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';

// what the grades change on this tab, nothing while the gpa module is hidden
class StudyGrades {
  const StudyGrades._(this.overview, this.earlier);

  static const none = StudyGrades._(null, {});

  factory StudyGrades.watch(
    BuildContext context,
    List<Course> courses, {
    required bool isVisible,
  }) {
    if (!isVisible) return none;
    final overview = context.watch<GradesStore>().overview(_uid(context));
    final earlier = overview.courseIdsOutsideCurrentSemester;
    // a semester without courses of its own would leave an empty list
    final hidesAll = courses.every((course) => earlier.contains(course.id));
    return StudyGrades._(overview, hidesAll ? const {} : earlier);
  }

  final GradesOverview? overview;

  // courses of another semester than the current one
  final Set<String> earlier;

  String? letterOf(String courseId) => overview?.letterOf(courseId);

  String semesterOf(String courseId) =>
      overview?.semesters
          .where((s) => s.courses.any((course) => course.id == courseId))
          .firstOrNull
          ?.name ??
      '';
}

bool isGpaVisible(BuildContext context) => context
    .watch<AppConfigService>()
    .isModuleVisible(gradusModule.flagId, _uid(context));

String _uid(BuildContext context) => context.select<AuthController, String>(
  (auth) => auth.currentUser?.uid ?? '',
);
