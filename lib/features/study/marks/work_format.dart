import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _longest = 6;

String formatAmount(AppLocalizations l10n, double amount) =>
    (NumberFormat.decimalPattern(
      l10n.localeName,
    )..maximumFractionDigits = 2).format(amount);

// cut and not rounded, so it never reads as the next letter
String formatPercentage(AppLocalizations l10n, double percentage) {
  final tenths = (percentage * 10 + 1e-6).floor() / 10;
  return formatAmount(l10n, tenths);
}

// what a field starts with, without separators it could not read back
String amountText(double amount) =>
    amount == amount.roundToDouble() ? '${amount.round()}' : '$amount';

// a comma counts as well, null for anything that is not a number
double? parseAmount(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

final amountFormatters = [
  FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
  LengthLimitingTextInputFormatter(_longest),
];
