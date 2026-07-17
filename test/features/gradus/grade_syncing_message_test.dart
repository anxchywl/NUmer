import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'grades_screen_fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('a grade that waits for its semester says so, $language', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(Locale(language));
      final grades = FakeGrades(boardTranscript())
        ..refuses = true
        ..isAwaiting = true;
      await pumpGrades(
        tester,
        grades,
        sectionOf(plainCourse('Calculus II')),
        language: language,
        textScale: 1.3,
        size: const Size(320, 700),
      );
      await tester.ensureVisible(find.text('Quizzes'));
      await tester.tap(find.text('Quizzes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();
      expect(find.text(l10n.gradesStillSyncing), findsOneWidget);
      expect(find.text(l10n.gradesSaveFailed), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a letter that waits for its semester says so', (tester) async {
    final grades = FakeGrades(boardTranscript())
      ..refuses = true
      ..isAwaiting = true;
    await pumpGrades(
      tester,
      grades,
      sectionOf(plainCourse('Programming Principles')),
    );
    await tester.tap(find.text('Final letter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B-'));
    await tester.pumpAndSettle();
    expect(grades.letters, isEmpty);
    expect(find.text('Still syncing, try again in a moment.'), findsOneWidget);
  });
}
