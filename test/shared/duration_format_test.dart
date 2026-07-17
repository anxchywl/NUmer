import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/l10n/app_localizations.dart';

void main() {
  for (final (language, expected) in [
    (
      'en',
      ['0 min', '< 1 min', '< 1 min', '1 min', '45 min', '1 h', '1 h 20 min'],
    ),
    (
      'ru',
      ['0 мин', '< 1 мин', '< 1 мин', '1 мин', '45 мин', '1 ч', '1 ч 20 мин'],
    ),
    (
      'kk',
      [
        '0 мин',
        '< 1 мин',
        '< 1 мин',
        '1 мин',
        '45 мин',
        '1 сағ',
        '1 сағ 20 мин',
      ],
    ),
  ]) {
    test('formats study time in $language', () {
      final l10n = lookupAppLocalizations(Locale(language));

      expect([
        for (final seconds in [0, 1, 59, 60, 45 * 60 + 59, 3600, 80 * 60])
          formatDuration(l10n, seconds),
      ], expected);
    });
  }

  test('under a minute is one number and its unit', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(durationParts(l10n, 20), [
      (text: '<\u00a01', isUnit: false),
      (text: 'min', isUnit: true),
    ]);
    expect(durationParts(l10n, 0).first, (text: '0', isUnit: false));
  });
}
