import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/features/courses/courses.dart';

import 'grades_screen_fakes.dart';

final _calculus = plainCourse('Calculus II');

FakeGrades _with(gradus.Course course) => FakeGrades(
  gradus.Transcript(
    semesters: [gradus.Semester(id: 'fall', name: 'Fall', position: 1)],
    courses: [course],
  ),
);

Finder _field(int index) => find.byType(TextField).at(index);

FilledButton _button(WidgetTester tester) =>
    tester.widget(find.byType(FilledButton));

void main() {
  setUpAll(initializeDateFormatting);

  Future<FakeGrades> pump(
    WidgetTester tester, {
    Course? course,
    FakeGrades? grades,
  }) async {
    final fake = grades ?? FakeGrades(boardTranscript());
    await pumpGrades(tester, fake, sectionOf(course ?? _calculus));
    return fake;
  }

  testWidgets('shows the letter, what keeps it and the work', (tester) async {
    await pump(tester);
    for (final text in [
      'Grades',
      'A-',
      '93.4%',
      '3.67 points, 6 credits',
      '82% on the final keeps A-',
      '20% of the grade',
      '96%',
      'Not yet',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
  });

  testWidgets('a pass shows no points and a score its own maximum', (
    tester,
  ) async {
    await pump(tester, course: plainCourse('Sport', credits: 2));
    expect(find.text('Final letter'), findsOneWidget);
    expect(find.text('2 credits'), findsOneWidget);

    await pump(
      tester,
      grades: _with(
        gradedCourse('Calculus II', outOf: 20, work: [('Lab', 20, 18.5)]),
      ),
    );
    expect(find.text('18.5 of 20'), findsOneWidget);
  });

  testWidgets('nothing graded is plain text', (tester) async {
    await pump(tester, course: plainCourse('New'));
    expect(find.text('No grades yet, 6 credits'), findsOneWidget);
    await pump(
      tester,
      grades: _with(gradedCourse('Calculus II', work: [('Final', 40, null)])),
    );
    expect(find.text('Nothing graded yet, 6 credits'), findsOneWidget);
    expect(find.text('Final'), findsOneWidget);
  });

  testWidgets('a course without credits says why', (tester) async {
    for (final credits in [null, 0.0, 25.0]) {
      await pump(tester, course: plainCourse('New', credits: credits));
      expect(
        find.text('To keep grades, give this course credits, up to 24'),
        findsOneWidget,
      );
      expect(find.text('Add grade'), findsNothing);
    }
  });

  testWidgets('a course without credits offers to set them', (tester) async {
    var opened = 0;
    for (final (language, label) in [
      ('en', 'Set credits'),
      ('ru', 'Указать кредиты'),
      ('kk', 'Кредит көрсету'),
    ]) {
      await pumpGrades(
        tester,
        FakeGrades(boardTranscript()),
        sectionOf(
          plainCourse('New', credits: null),
          onSetCredits: () => opened++,
        ),
        language: language,
        textScale: 1.3,
        size: const Size(320, 700),
      );
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(opened, 3);
  });

  testWidgets('a grade and a work are read in one line', (tester) async {
    await pump(tester);

    expect(
      find.bySemanticsLabel('A-, 93.4%, 3.67 points, 6 credits'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Quizzes, 20% of the grade, 96%'),
      findsOneWidget,
    );
  });

  testWidgets('a grade is added with a comma or a dot', (tester) async {
    final grades = await pump(
      tester,
      grades: _with(gradedCourse('Calculus II', work: [('Lab', 70, 90)])),
    );
    await tester.tap(find.text('Add grade'));
    await tester.pumpAndSettle();
    expect(_button(tester).onPressed, isNull);
    expect(
      find.text('Leave the score empty until it is graded'),
      findsOneWidget,
    );
    await tester.enterText(_field(0), ' Final ');
    await tester.enterText(_field(1), '17,5');
    await tester.enterText(_field(2), '20');
    await tester.enterText(_field(3), '12.25');
    await tester.pumpAndSettle();
    expect(find.text('17.75% of the grade is left after this'), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    final (course, work, _) = grades.saved.single;
    expect(course, 'Calculus II');
    expect(
      (work.name, work.score, work.outOf, work.weight),
      ('Final', 17.5, 20, 12.25),
    );
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('the hint names what is wrong and nothing is saved', (
    tester,
  ) async {
    await pump(
      tester,
      grades: _with(gradedCourse('Calculus II', work: [('Lab', 70, 90)])),
    );
    await tester.tap(find.text('Add grade'));
    await tester.pumpAndSettle();
    await tester.enterText(_field(0), 'Final');
    Future<void> expectHint(int field, String text, String hint) async {
      final before = tester.widget<TextField>(_field(field)).controller!.text;
      await tester.enterText(_field(field), text);
      await tester.pumpAndSettle();
      expect(find.text(hint), findsOneWidget);
      expect(_button(tester).onPressed, isNull);
      await tester.enterText(_field(field), before);
    }

    await expectHint(3, '30,01', 'Only 30% of the grade is left');
    await expectHint(3, '0', 'The weight and the maximum must be above 0');
    await expectHint(1, '101', 'The score is above 100');
    await tester.enterText(_field(3), '30');
    await tester.enterText(_field(1), '1');
    await tester.pumpAndSettle();
    expect(find.text('The weights add up to 100%'), findsOneWidget);
    expect(_button(tester).onPressed, isNotNull);
    // letters and a second separator never get in
    await tester.enterText(_field(1), '1.2.3');
    expect(tester.widget<TextField>(_field(1)).controller!.text, '1');
  });

  testWidgets('an untouched weight keeps the decimals it hides', (
    tester,
  ) async {
    final grades = await pump(
      tester,
      grades: _with(gradedCourse('Calculus II', work: [('Lab', 33.333, 90)])),
    );
    await tester.tap(find.text('Lab'));
    await tester.pumpAndSettle();
    await tester.enterText(_field(1), '95');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(grades.saved.single.$2.weight, 33.333);
    expect(grades.saved.single.$2.score, 95);
  });

  testWidgets('a write that fails keeps the form and says so', (tester) async {
    final grades = await pump(tester);
    grades.refuses = true;
    await tester.tap(find.text('Quizzes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Could not save the grade.'), findsOneWidget);
    expect(_button(tester).onPressed, isNotNull);
  });

  testWidgets('deleted work can be brought back to its place', (tester) async {
    final grades = await pump(tester);
    await tester.tap(find.text('Midterm 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete grade'));
    await tester.pumpAndSettle();
    expect(find.text('Midterm 1'), findsNothing);
    expect(find.text('Midterm 1 deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final (_, work, at) = grades.saved.single;
    expect((work.name, work.score, at), ('Midterm 1', 92, 2));
  });

  testWidgets('a refused undo says why', (tester) async {
    for (final (isAwaiting, text) in [
      (true, 'Still syncing, try again in a moment.'),
      (false, 'Could not save the grade.'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      final grades = await pump(tester);
      await tester.tap(find.text('Midterm 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete grade'));
      await tester.pumpAndSettle();
      grades
        ..refuses = true
        ..isAwaiting = isAwaiting;
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('grades that wait for their semester say so', (tester) async {
    final grades = FakeGrades(boardTranscript())..isAwaiting = true;
    await pump(tester, course: plainCourse('New'), grades: grades);

    expect(find.text('Still syncing, try again in a moment.'), findsOneWidget);
    expect(find.textContaining('No grades yet'), findsNothing);
    expect(find.text('Add grade'), findsNothing);

    grades
      ..isAwaiting = false
      ..setCurrentSemester('u1', 'fall');
    await tester.pumpAndSettle();
    expect(find.text('No grades yet, 6 credits'), findsOneWidget);
    expect(find.text('Add grade'), findsOneWidget);
  });

  testWidgets('typing leaves the active group and done', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Quizzes'));
    await tester.pumpAndSettle();
    final height = tester.getSize(find.byType(BottomSheet)).height;
    expect(height, lessThanOrEqualTo(844 * 0.8));

    await tester.showKeyboard(_field(0));
    tester.view.viewInsets = const FakeViewPadding(bottom: 600);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Weight, %'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Delete grade'), findsNothing);

    // next opens the numbers, which stay together
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text('The weights add up to 100%'), findsOneWidget);

    await tester.tap(find.text('Done'));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(4));
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('a final letter is chosen from the form and changed later', (
    tester,
  ) async {
    final grades = await pump(tester, course: plainCourse('New'));
    await tester.tap(find.text('Add grade'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set the final letter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B-'));
    await tester.pumpAndSettle();
    expect(grades.letters.single, ('New', 'B-'));

    await pump(
      tester,
      grades: grades,
      course: plainCourse('Programming Principles'),
    );
    await tester.tap(find.text('Final letter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove the letter'));
    await tester.pumpAndSettle();
    expect(grades.letters.last, ('Programming Principles', null));
  });

  testWidgets('marked work leaves only letters without points to choose', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Add grade'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set the final letter'));
    await tester.pumpAndSettle();
    expect(find.text('W'), findsOneWidget);
    expect(find.text('B-'), findsNothing);
  });

  const long = 'Introduction to the comparative history of political thought';
  for (final language in ['en', 'ru', 'kk']) {
    for (final brightness in Brightness.values) {
      testWidgets('fits 320 points with big text, $language $brightness', (
        tester,
      ) async {
        Future<void> show(Course course, FakeGrades grades) => pumpGrades(
          tester,
          grades,
          sectionOf(course),
          language: language,
          brightness: brightness,
          textScale: 1.3,
          size: const Size(320, 568),
        );
        await show(
          _calculus,
          _with(
            gradedCourse(
              'Calculus II',
              work: [(long, 33.33, 90), ('Final', 66.67, null)],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(find.text('Final'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Final'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(BottomSheet)).height,
          lessThanOrEqualTo(568 * 0.8 + 0.01),
        );
        await show(
          plainCourse('New', credits: null),
          FakeGrades(boardTranscript()),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
