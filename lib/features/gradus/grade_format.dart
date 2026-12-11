import 'package:intl/intl.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'grades_overview.dart';
import 'term.dart';

String formatCredits(AppLocalizations l10n, double credits) =>
    l10n.homeGpaCredits(
      credits,
      NumberFormat.decimalPattern(l10n.localeName).format(credits),
    );

String semesterTitle(AppLocalizations l10n, SemesterResult semester) =>
    semester.name.isEmpty
    ? l10n.homeGpaSemester
    : Term.parse(semester.name)?.name(l10n) ?? semester.name;

String semesterNameOn(AppLocalizations l10n, DateTime day) =>
    Term.on(day).name(l10n);
