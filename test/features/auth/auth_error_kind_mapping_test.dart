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

  test('codes of the server map to what the person can do', () {
    expect(
      {
        for (final code in [
          'user-disabled',
          'too-many-requests',
          'network-request-failed',
          'internal-error',
        ])
          code: authErrorKindFor(code),
      },
      {
        'user-disabled': AuthErrorKind.accountDisabled,
        'too-many-requests': AuthErrorKind.tooManyAttempts,
        'network-request-failed': AuthErrorKind.offline,
        'internal-error': AuthErrorKind.signInFailed,
      },
    );
  });
}
