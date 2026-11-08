import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';

String _typed(String text) => profileNameFormatters
    .fold(
      TextEditingValue(text: text),
      (value, formatter) =>
          formatter.formatEditUpdate(TextEditingValue.empty, value),
    )
    .text;

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('names of every alphabet, a hyphen and an apostrophe stay', () {
    for (final name in [
      'Aru',
      'Мария',
      'Әлішер Құңғіөұһ',
      'Anna-Maria',
      "O'Neil",
      // the apostrophe of the ios keyboard
      'O’Neil',
      'José 2',
    ]) {
      expect(_typed(name), name);
      expect(profileNameError(l10n, name), isNull, reason: name);
    }
  });

  test('other signs are not taken and a name needs a letter', () {
    expect(_typed('Aru_@!'), 'Aru');
    expect(_typed('a' * 40), hasLength(maxProfileName));
    expect(profileNameError(l10n, ' '), l10n.nameRequired);
    expect(profileNameError(l10n, 'A'), l10n.displayNameLength);
    expect(profileNameError(l10n, '--'), l10n.displayNameInvalidChars);
    expect(profileNameError(l10n, 'Aru@'), l10n.displayNameInvalidChars);
  });
}
