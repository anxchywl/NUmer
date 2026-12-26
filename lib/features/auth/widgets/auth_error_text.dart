import 'package:flutter/widgets.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../data/auth_error_kind.dart';

String authErrorText(AppLocalizations l10n, AuthErrorKind kind) {
  return switch (kind) {
    AuthErrorKind.universityOnly => l10n.authUniversityOnly,
    AuthErrorKind.accountDisabled => l10n.authAccountDisabled,
    AuthErrorKind.tooManyAttempts => l10n.authTooManyAttempts,
    AuthErrorKind.offline => l10n.codeOffline,
    AuthErrorKind.signInFailed => l10n.authSignInFailed,
    AuthErrorKind.dataDownloadFailed => l10n.authDataDownloadFailed,
    AuthErrorKind.sessionExpired => l10n.authSessionExpired,
  };
}

void showAuthError(BuildContext context, AuthErrorKind kind) {
  final l10n = AppLocalizations.of(context)!;
  showAppMessage(context, authErrorText(l10n, kind), isError: true);
}
