import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/features/gradus/gradus.dart';

import 'grades_screen_fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final opened = <String>[];
  var edits = 0;
  setUp(() {
    opened.clear();
    edits = 0;
  });

  final screen = GpaScreen(
    onOpenCourse: (_, id) => opened.add(id),
    onEditSemesters: (_) => edits++,
  );

  Finder letterField() => find.byType(TextField);

  testWidgets('shows the current gpa, the figures and every semester', (
    tester,
  ) async {
    await pumpGrades(tester, FakeGrades(boardTranscript(), goal: 3.5), screen);
    for (final text in [
      '3.44  B+',
      '0.06 below target',
      '3.50',
      'All semesters',
      '3.44, 18 credits',
      '3.33, 8 credits',
      'No grade',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tester.tap(find.text('Calculus I'));
    expect(opened, ['Calculus I']);
    await tester.scrollUntilVisible(find.text('Edit semesters'), 100);
    await tester.tap(find.text('Edit semesters'));
    expect(edits, 1);
  });

  testWidgets('empty is one line and the way to semesters', (tester) async {
    for (final transcript in [
      gradus.Transcript.empty,
      gradus.Transcript(
        semesters: [gradus.Semester(id: 's', name: 'Fall 2026')],
      ),
    ]) {
      await pumpGrades(tester, FakeGrades(transcript), screen);
      expect(find.text('No grades yet'), findsOneWidget);
      expect(find.text('Target'), findsNothing);
      await tester.tap(find.text('Edit semesters'));
    }
    expect(edits, 2);
  });

  testWidgets('courses without a grade have no gpa yet', (tester) async {
    await pumpGrades(
      tester,
      FakeGrades(
        gradus.Transcript(
          semesters: [gradus.Semester(id: 'fall', name: 'Fall 2026')],
          courses: [gradedCourse('Calculus'), gradedCourse('Physics')],
        ),
        goal: 3.5,
      ),
      screen,
    );
    expect(find.text('No grades yet'), findsOneWidget);
    expect(find.text('Not yet'), findsOneWidget);
    expect(find.text('12 credits'), findsOneWidget);
    // one semester leaves nothing to choose
    expect(find.text('Current semester'), findsNothing);
  });

  testWidgets('the target is typed, stepped and cleared', (tester) async {
    final grades = FakeGrades(boardTranscript());
    await pumpGrades(tester, grades, screen);
    Future<void> open() async {
      await tester.tap(find.text('Target'));
      await tester.pumpAndSettle();
    }

    FilledButton save() => tester.widget(find.byType(FilledButton));

    expect(find.text('Not set'), findsOneWidget);
    await open();
    expect(tester.widget<TextField>(letterField()).controller!.text, '3.50');
    expect(save().onPressed, isNotNull);
    expect(find.text('Clear target'), findsNothing);
    for (final wrong in ['4.01', '0', ',']) {
      await tester.enterText(letterField(), wrong);
      await tester.pump();
      expect(save().onPressed, isNull, reason: wrong);
    }
    await tester.enterText(letterField(), '3,99');
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel('Raise by 0.01'));
      await tester.pump();
    }
    expect(tester.widget<TextField>(letterField()).controller!.text, '4.00');
    await tester.tap(find.bySemanticsLabel('Lower by 0.01'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(grades.goal, 3.99);
    expect(find.text('3.99'), findsOneWidget);

    await open();
    await tester.tap(find.text('Clear target'));
    await tester.pumpAndSettle();
    expect(grades.goal, isNull);
  });

  testWidgets('typing a target leaves the field and save', (tester) async {
    await pumpGrades(tester, FakeGrades(boardTranscript(), goal: 3.5), screen);
    await tester.tap(find.text('Target'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(letterField());
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.text('Clear target'), findsNothing);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('another semester becomes current, the newest stays automatic', (
    tester,
  ) async {
    final grades = FakeGrades(boardTranscript());
    await pumpGrades(tester, grades, screen);
    Future<void> pick(String name) async {
      await tester.tap(find.text('Current semester'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(name),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pick('Spring 2026');
    expect(find.text('3.33  B+'), findsOneWidget);
    await pick('Fall 2026');
    expect(grades.semesterChoices, ['spring', null]);
  });

  const long = 'Introduction to the comparative history of political thought';
  for (final language in ['en', 'ru', 'kk']) {
    for (final brightness in Brightness.values) {
      testWidgets('fits 320 points with big text, $language $brightness', (
        tester,
      ) async {
        for (final transcript in [
          gradus.Transcript.empty,
          gradus.Transcript(
            semesters: [
              gradus.Semester(id: 'fall', name: long, position: 2),
              gradus.Semester(id: 'spring', name: ''),
            ],
            courses: [
              gradedCourse(long, letter: 'A-', credits: 7.5),
              gradedCourse('$long 2'),
            ],
          ),
        ]) {
          await pumpGrades(
            tester,
            FakeGrades(transcript, goal: 3.5),
            screen,
            language: language,
            brightness: brightness,
            textScale: 1.3,
            size: const Size(320, 568),
          );
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -900),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
