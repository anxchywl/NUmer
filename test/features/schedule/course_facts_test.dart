import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/data/course_rules.dart';
import 'package:numer_app/features/schedule/widgets/class_texts.dart';
import 'package:numer_app/features/schedule/widgets/course_facts.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import 'schedule_fixture.dart';

void main() {
  final unknown = section('1L', const [], seats: 0, taken: 4);
  final full = section('2L', const [], taken: 10);

  test('enrollment alone does not establish capacity', () {
    expect(unknown.hasSeats, isFalse);
    expect(unknown.isFull, isFalse);
    expect(full.isFull, isTrue);
    expect(section('3L', const [], taken: 12).isFull, isTrue);
  });

  test('a cross-listed course can have a known empty entry', () {
    const rules = CourseRulebook({
      '826': {
        'B 1': ['', '', ''],
      },
    });
    expect(rules.of('826', 'A 1 / B 1'), isNotNull);
    expect(rules.of('826', 'A 1'), isNull);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'missing requirements and mixed capacities in ${locale.languageCode}',
      (tester) async {
        final l10n = await AppLocalizations.delegate.load(locale);
        final subject = course('TEST 101', {
          'L': [unknown, full],
          'Lb': [full],
        });
        expect(seatsText(l10n, unknown), isNull);
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            MaterialApp(
              theme: NumerTheme.build(
                seed: Colors.indigo,
                brightness: brightness,
              ),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Column(
                  children: [
                    CourseFacts(
                      course: subject,
                      rules: rulebook.of('826', subject.code),
                    ),
                    CourseFacts(
                      course: physics,
                      rules: rulebook.of('826', physics.code),
                      hasSeats: false,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.courseRequirementsUnknown), findsOneWidget);
          expect(find.text(l10n.classFull), findsOneWidget);
          expect(find.text(l10n.classLecture), findsNothing);
          expect(find.text(l10n.classLab), findsOneWidget);
          expect(find.text('Calculus I'), findsOneWidget);
        }
      },
    );
  }
}
