import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/features/auth/auth.dart';

import 'grades_overview.dart';
import 'grades_store.dart';

// the remote flag that shows grades at all
const gpaFlag = 'gradus';

String watchGradesUid(BuildContext context) => context
    .select<AuthController, String>((auth) => auth.currentUser?.uid ?? '');

String readGradesUid(BuildContext context) =>
    context.read<AuthController>().currentUser?.uid ?? '';

bool readHasGrades(BuildContext context) => context
    .read<AppConfigService>()
    .isModuleVisible(gpaFlag, readGradesUid(context));

// null while grades are hidden, then no letter can be seen or removed
GradesOverview? watchGrades(BuildContext context) {
  final uid = watchGradesUid(context);
  final isVisible = context.watch<AppConfigService>().isModuleVisible(
    gpaFlag,
    uid,
  );
  return isVisible ? context.watch<GradesStore>().overview(uid) : null;
}

// courses with a final letter, they take no more study time
Set<String> watchCompletedCourses(BuildContext context) =>
    watchGrades(context)?.completedCourseIds ?? const {};
