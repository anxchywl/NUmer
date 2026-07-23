import 'package:intl/intl.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// today, or the weekday with its date, and the year once it is another one
String dayName(AppLocalizations l10n, DateTime day, {DateTime? now}) {
  final today = (now ?? DateTime.now()).startOfDay;
  if (day.startOfDay == today) return l10n.today;
  final pattern = day.year == today.year ? 'EEEE d MMM' : 'EEEE d MMM y';
  final name = DateFormat(pattern, l10n.localeName).format(day);
  return toBeginningOfSentenceCase(name.replaceAll('.', ''));
}

String clockTime(AppLocalizations l10n, DateTime time) =>
    DateFormat.Hm(l10n.localeName).format(time);
