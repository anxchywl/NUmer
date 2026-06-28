import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:numer_app/l10n/app_localizations.dart';

String upcomingWhen(AppLocalizations l10n, DateTime startsAt, DateTime now) {
  final start = startsAt.toLocal();
  final current = now.toLocal();
  final startDay = DateUtils.dateOnly(start);
  final tomorrow = DateTime(current.year, current.month, current.day + 1);
  final day = switch (startDay) {
    _ when startDay == DateUtils.dateOnly(current) => l10n.today,
    _ when startDay == tomorrow => l10n.tomorrow,
    _ => DateFormat.MMMd(l10n.localeName).format(start),
  };
  return '$day, ${DateFormat.Hm(l10n.localeName).format(start)}';
}
