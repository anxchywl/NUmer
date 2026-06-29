import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/upcoming_section.dart';
import 'package:numer_app/l10n/app_localizations.dart';

Future<String> _when(
  WidgetTester tester,
  Locale locale,
  DateTime startsAt,
  DateTime now,
) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(),
    ),
  );
  await tester.pumpAndSettle();
  final context = tester.element(find.byType(Scaffold));
  return upcomingWhen(AppLocalizations.of(context)!, startsAt, now);
}

void main() {
  final now = DateTime(2026, 12, 31, 12);
  for (final (language, startsAt, text) in [
    ('en', DateTime(2026, 12, 31, 18), 'Today, 18:00'),
    ('en', DateTime(2027, 1, 1, 9, 30), 'Tomorrow, 09:30'),
    ('en', DateTime(2027, 1, 2, 9, 30), 'Jan 2, 09:30'),
    ('ru', DateTime(2026, 12, 31, 18), 'Сегодня, 18:00'),
    ('ru', DateTime(2027, 1, 1, 9, 30), 'Завтра, 09:30'),
    ('kk', DateTime(2026, 12, 31, 18), 'Бүгін, 18:00'),
  ]) {
    testWidgets('$language reads $text', (tester) async {
      expect(await _when(tester, Locale(language), startsAt, now), text);
    });
  }

  testWidgets('a utc start is read in local time', (tester) async {
    final startsAt = DateTime(2026, 12, 31, 18).toUtc();

    expect(
      await _when(tester, const Locale('en'), startsAt, now),
      'Today, 18:00',
    );
  });
}
