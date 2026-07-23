import 'package:numer_app/l10n/app_localizations.dart';

import 'grades_store.dart';

// why a write of this course was refused, as far as a person can do something about it
String gradeFailureText(
  AppLocalizations l10n,
  GradesStore store, {
  required String uid,
  required String courseId,
}) => store.awaitsSemester(uid, courseId)
    ? l10n.gradesStillSyncing
    : l10n.gradesSaveFailed;
