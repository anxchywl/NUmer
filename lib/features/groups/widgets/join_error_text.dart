import 'package:numer_app/features/groups/data/join_failure.dart';
import 'package:numer_app/l10n/app_localizations.dart';

String joinErrorText(AppLocalizations l10n, Object error) {
  if (error is JoinLimitReached) return l10n.joinLimitReached;
  if (error is JoinAttemptsExceeded) return l10n.joinTooManyAttempts;
  return l10n.joinError(error.toString());
}
