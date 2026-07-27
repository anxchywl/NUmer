import 'package:numer_app/features/groups/data/join_failure.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _wrongCode = {'Incorrect join code.', 'Invalid join code format.'};

String joinErrorText(AppLocalizations l10n, Object error) => switch (error) {
  JoinLimitReached() => l10n.joinLimitReached,
  JoinAttemptsExceeded() => l10n.joinTooManyAttempts,
  JoinFailed(:final message) when _wrongCode.contains(message) =>
    l10n.joinCodeWrong,
  _ => l10n.joinError,
};
