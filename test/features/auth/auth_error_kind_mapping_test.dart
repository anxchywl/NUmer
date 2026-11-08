import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    test('every kind has text in ${locale.languageCode}', () {
      final l10n = lookupAppLocalizations(locale);

      for (final kind in AuthErrorKind.values) {
        expect(authErrorText(l10n, kind), isNotEmpty, reason: kind.name);
      }
    });
  }

  test('a registered address maps to the sign in or reset hint', () {
    final l10n = lookupAppLocalizations(
      AppLocalizations.supportedLocales.first,
    );
    final kind = authErrorKindFor('email-already-in-use');

    expect(kind, AuthErrorKind.emailInUse);
    expect(authErrorText(l10n, kind), l10n.emailInUseHint);
  });

  test('a refused password and a missing connection say so', () {
    for (final code in [
      'invalid-credential',
      'invalid-login-credentials',
      'wrong-password',
      'user-not-found',
    ]) {
      expect(authErrorKindFor(code), AuthErrorKind.wrongCredentials);
    }
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final kind = authErrorKindFor('network-request-failed');
      expect(authErrorText(l10n, kind), l10n.codeOffline);
    }
  });

  test('an unlisted code maps to the general failure', () {
    expect(authErrorKindFor('internal-error'), AuthErrorKind.signInFailed);
  });
}
