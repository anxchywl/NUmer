import 'package:numer_app/l10n/app_localizations.dart';

// for a duration in a sentence, a number stays with its unit
String unbrokenDuration(AppLocalizations l10n, int seconds) =>
    formatDuration(l10n, seconds).replaceAll(' ', '\u00a0');

String formatDuration(AppLocalizations l10n, int seconds) {
  if (seconds > 0 && seconds < 60) return l10n.durationUnderMinute;
  final totalMinutes = seconds ~/ 60;
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return l10n.durationMinutes(minutes);
  if (minutes == 0) return l10n.durationHours(hours);
  return l10n.durationHoursMinutes(hours, minutes);
}
