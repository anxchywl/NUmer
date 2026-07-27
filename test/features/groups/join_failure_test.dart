import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/data/join_failure.dart';
import 'package:numer_app/features/groups/widgets/join_error_text.dart';
import 'package:numer_app/l10n/app_localizations.dart';

void main() {
  test('the daily join limit becomes JoinLimitReached', () {
    final failure = joinFailure(
      FirebaseFunctionsException(
        code: 'resource-exhausted',
        message: 'Too many groups joined today. Try again tomorrow.',
      ),
    );

    expect(failure, isA<JoinLimitReached>());
  });

  test(
    'too many wrong codes for a private group become JoinAttemptsExceeded',
    () {
      final failure = joinFailure(
        FirebaseFunctionsException(
          code: 'resource-exhausted',
          message: 'Too many attempts. Try again later.',
        ),
        privateGroup: true,
      );

      expect(failure, isA<JoinAttemptsExceeded>());
    },
  );

  test('another failure reads as its message without a prefix', () {
    final failure = joinFailure(
      FirebaseFunctionsException(code: 'not-found', message: 'Group not found'),
    );

    expect(failure, isNot(isA<JoinLimitReached>()));
    expect(failure.toString(), 'Group not found');
  });

  test('the limit shows the localized text, not the server message', () {
    for (final code in ['en', 'ru', 'kk']) {
      final l10n = lookupAppLocalizations(Locale(code));
      expect(
        joinErrorText(l10n, const JoinLimitReached()),
        l10n.joinLimitReached,
      );
      expect(
        joinErrorText(l10n, const JoinAttemptsExceeded()),
        l10n.joinTooManyAttempts,
      );
    }
    final en = lookupAppLocalizations(const Locale('en'));
    expect(
      joinErrorText(en, const JoinFailed('Incorrect join code.')),
      en.joinCodeWrong,
    );
    expect(joinErrorText(en, const JoinFailed('internal')), en.joinError);
    expect(joinErrorText(en, Exception('x')), en.joinError);
  });
}
