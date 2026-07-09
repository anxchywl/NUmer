import 'package:flutter/services.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'grade_format.dart';
import 'grade_need.dart';

// one number, a comma or a dot, no more decimals than gradus counts
final TextInputFormatter gradeNumberFormatter = TextInputFormatter.withFunction(
  (before, after) {
    final isNumber = RegExp(r'^\d{0,4}([.,]\d{0,2})?$').hasMatch(after.text);
    return isNumber ? after : before;
  },
);

// what the line under the fields says and whether the form can be saved
({bool isReady, bool isError, String text}) checkGradeForm(
  AppLocalizations l10n, {
  required String name,
  required double? score,
  required double? outOf,
  required double? weight,
  required double weightOfOthers,
}) {
  String amount(double value) => formatAmount(l10n.localeName, value);
  ({bool isReady, bool isError, String text}) error(String text) =>
      (isReady: false, isError: true, text: text);

  final left = 10000 - hundredths(weightOfOthers);
  final own = hundredths(weight ?? 0);
  if (own > left || left == 0) {
    return error(
      left == 0
          ? l10n.gradesHintTaken
          : l10n.gradesHintOver(amount(left / 100)),
    );
  }
  if ((weight != null && own == 0) || outOf == 0) {
    return error(l10n.gradesHintZero);
  }
  if (score != null && outOf != null && score > outOf) {
    return error(l10n.gradesHintScore(amount(outOf)));
  }
  return (
    isReady: name.trim().isNotEmpty && weight != null && outOf != null,
    isError: false,
    text: score == null
        ? l10n.gradesHintLater
        : own == left
        ? l10n.gradesHintFull
        : l10n.gradesHintAfter(amount((left - own) / 100)),
  );
}
