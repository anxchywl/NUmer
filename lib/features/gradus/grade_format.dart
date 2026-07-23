import 'package:intl/intl.dart';

import 'package:numer_app/l10n/app_localizations.dart';

// weights and scores, as many decimals as they were given up to two
String formatAmount(String locale, double value) =>
    NumberFormat('0.##', locale).format(value);

// cut and not rounded, 94.96 is not yet the 95 of the next letter
String formatPercent(String locale, double percent) =>
    NumberFormat('0.#', locale).format((percent * 10 + 1e-6).floor() / 10);

String formatCredits(AppLocalizations l10n, double credits) =>
    l10n.homeGpaCredits(
      credits,
      NumberFormat.decimalPattern(l10n.localeName).format(credits),
    );

double? parseAmount(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

String semesterNameOn(AppLocalizations l10n, DateTime day) {
  final year = '${day.year}';
  return switch (day.month) {
    >= DateTime.august => l10n.semesterFall(year),
    >= DateTime.june => l10n.semesterSummer(year),
    _ => l10n.semesterSpring(year),
  };
}
