import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

String clockText(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = seconds % 3600 ~/ 60;
  final rest = '${seconds % 60}'.padLeft(2, '0');
  if (hours == 0) return '$minutes:$rest';
  return '$hours:${'$minutes'.padLeft(2, '0')}:$rest';
}

// seconds only when there are some
String lengthText(AppLocalizations l10n, int seconds) =>
    seconds % 60 == 0 ? formatDuration(l10n, seconds) : clockText(seconds);
