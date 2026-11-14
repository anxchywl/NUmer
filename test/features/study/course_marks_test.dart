import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/study/marks/syllabus_import.dart';
import 'package:numer_app/features/study/marks/syllabus_review.dart';
import 'package:numer_app/features/study/marks/work_form.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../time_zones/session_storage.dart';
import 'study_fakes.dart';

StudyState _state() => StudyState(courses: [studyCourse('a', name: 'Algebra')]);

FakeGrades _with(List<(String, double, double?)> work, {String? letter}) =>
    grades(
      current: [gradedCourse('a', work: work, letter: letter)],
    )..halves['a'] = CourseHalf.grades;

Future<void> _open(
  WidgetTester tester, {
  StudyState? state,
  FakeGrades? grades,
  FakeSyllabus? syllabus,
  bool hasGpa = true,
  bool isNew = false,
  String language = 'en',
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  final shown = state ?? _state();
  await pumpStudy(
    tester,
    shown,
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => isNew
              ? addCourse(context)
              : openCourseSheet(context, shown.courses.first),
          child: const Text('open'),
        ),
      ),
    ),
    grades: grades ?? _with([]),
    syllabus: syllabus,
    hasGpa: hasGpa,
    language: language,
    textScale: textScale,
    size: size,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.widgetWithText(TextField, label);

Finder _scoreField(int index) => find.byType(TextField).at(index);

bool _isOpen(WidgetTester tester, String tooltip) =>
    tester
        .widgetList<NumerSheetBarAction>(find.byType(NumerSheetBarAction))
        .singleWhere((action) => action.tooltip == tooltip)
        .onPressed !=
    null;

void main() {
  useSessionStorage();

  testWidgets('a new course turns into its timer in the same sheet', (
    tester,
  ) async {
    for (final hasGpa in [true, false]) {
      await _open(
        tester,
        state: StudyState(courses: []),
        grades: noGrades(),
        hasGpa: hasGpa,
        isNew: true,
      );
      expect(_isOpen(tester, 'Save'), isFalse);
      await _type(tester, _field('Course name'), 'Physics');
      await _tap(tester, find.byTooltip('Save'));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Stopwatch').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Grade'), hasGpa ? findsOneWidget : findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a long list is as high as the timer and scrolls in it', (
    tester,
  ) async {
    final long = [for (var i = 0; i < 12; i++) ('Quiz $i', 5.0, 90.0)];
    await _open(tester, grades: _with(long)..halves['a'] = CourseHalf.time);
    final sheet = tester.getRect(find.byType(BottomSheet));
    for (final half in [
      find.byTooltip(RegExp('^Grade')),
      find.byTooltip('Timer'),
    ]) {
      await tester.tap(half);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.getRect(find.byType(BottomSheet)), sheet);
      }
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox());

    await _open(tester, grades: _with(long));
    await _tap(tester, find.text('Quiz 11'));
    expect(find.text('Quiz 11'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty grades shrink the sheet to their buttons and back', (
    tester,
  ) async {
    await _open(tester, grades: _with([])..halves['a'] = CourseHalf.time);
    double height() => tester.getSize(find.byType(BottomSheet)).height;
    final full = height();

    await tester.tap(find.byTooltip(RegExp('^Grade')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final halfway = height();
    await tester.pumpAndSettle();
    final short = height();
    expect(halfway, inExclusiveRange(short, full));
    final header = tester.getRect(find.byTooltip('Timer')).bottom;
    final first = tester.getRect(find.byType(FilledButton).first).top;
    expect(first - header, lessThan(32));

    await tester.tap(find.byTooltip('Timer'));
    await tester.pumpAndSettle();
    expect(height(), full);
    expect(find.text('Stopwatch').hitTestable(), findsOneWidget);
  });

  testWidgets('empty grades offer the syllabus, one by hand and the letter', (
    tester,
  ) async {
    await _open(tester, syllabus: FakeSyllabus());
    for (final way in ['Choose syllabus', 'Add assignment', 'Final grade']) {
      expect(find.text(way).hitTestable(), findsOneWidget, reason: way);
    }
  });

  testWidgets('a course opens where it has something', (tester) async {
    final timed = _state()..minutes['a'] = 30;
    await _open(tester, state: timed, grades: _with([])..halves.clear());
    expect(find.text('Stopwatch').hitTestable(), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _open(tester, grades: _with([('Quiz', 20, 90)])..halves.clear());
    expect(find.text('Quiz'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _open(tester, grades: _with([])..halves.clear());
    expect(find.text('Stopwatch').hitTestable(), findsOneWidget);
  });

  testWidgets('assignments are added and marked by hand', (tester) async {
    final grades = _with([]);
    await _open(tester, grades: grades);
    expect(find.text('Choose syllabus'), findsNothing);

    await _tap(tester, find.text('Add assignment'));
    expect(_isOpen(tester, 'Save'), isFalse);
    await _type(tester, _field('Name'), 'Midterm');
    await _type(tester, _field('Weight, %'), '40,5');
    expect(find.text('40.5% in total'), findsOneWidget);
    await _tap(tester, find.byTooltip('Save'));
    expect(find.text('59.5% left'), findsOneWidget);

    await _tap(tester, find.text('Midterm'));
    await _type(tester, _scoreField(0), '120');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Done'))
          .onPressed,
      isNull,
    );
    await _type(tester, _scoreField(0), '87');
    await _tap(tester, find.text('Done'));

    expect(find.text('87/100'), findsOneWidget);
    expect(find.text('B+'), findsOneWidget);
    expect(find.text('87%, 40.5% marked'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
  });

  testWidgets('an empty score takes the mark away', (tester) async {
    await _open(tester, grades: _with([('Quiz', 20, 90)]));
    await _tap(tester, find.text('Quiz'));
    await _type(tester, _scoreField(0), '');
    await _tap(tester, find.text('Done'));
    expect(find.text('90/100'), findsNothing);
    expect(find.text('20%'), findsOneWidget);
  });

  testWidgets('a weight above what is left cannot be saved', (tester) async {
    await _open(tester, grades: _with([('Quiz', 60, null), ('Lab', 30, null)]));
    await _tap(tester, find.text('Quiz'));
    await _tap(tester, find.byTooltip('Edit'));
    await _type(tester, _field('Weight, %'), '71');
    expect(find.text('101% in total'), findsOneWidget);
    expect(_isOpen(tester, 'Save'), isFalse);

    await _type(tester, _field('Weight, %'), '70');
    await _tap(tester, find.byTooltip('Save'));
    await _tap(tester, find.byTooltip('Back'));
    expect(find.text('70%'), findsOneWidget);
    expect(find.text('Add assignment'), findsNothing);
  });

  testWidgets('an assignment is deleted after the question', (tester) async {
    final grades = _with([('Quiz', 60, 90), ('Lab', 30, null)]);
    await _open(tester, grades: grades);
    await _tap(tester, find.text('Quiz'));
    await _tap(tester, find.byTooltip('Edit'));
    await _tap(tester, find.byTooltip('Delete'));
    expect(grades.savedWork, isEmpty);
    await _tap(tester, find.widgetWithText(FilledButton, 'Delete'));

    expect(grades.savedWork.single.remove, {'Quiz'});
    expect(find.text('Quiz'), findsNothing);
    expect(find.text('Lab'), findsOneWidget);
  });

  testWidgets('a refused save keeps what was typed', (tester) async {
    final grades = _with([])..answer = GradeSaved.failed;
    await _open(tester, grades: grades);
    await _tap(tester, find.text('Add assignment'));
    await _type(tester, _field('Name'), 'Midterm');
    await _type(tester, _field('Weight, %'), '40');
    await _tap(tester, find.byTooltip('Save'));

    expect(find.text('Could not save the assignments.'), findsOneWidget);
    expect(find.text('Midterm'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an assignment removed elsewhere leaves its step', (
    tester,
  ) async {
    final grades = _with([('Quiz', 60, 90)]);
    await _open(tester, grades: grades);
    await _tap(tester, find.text('Quiz'));
    expect(find.text('Done'), findsOneWidget);
    await grades.saveWork('u1', 'a', remove: {'Quiz'}, newSemesterName: '');
    await tester.pumpAndSettle();
    expect(find.text('Done').hitTestable(), findsNothing);
    expect(find.text('Add assignment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('a syllabus', () {
    List<WorkItem> found(List<(String, double)> work) => [
      for (final (name, weight) in work)
        WorkItem(id: name, name: name, weight: weight),
    ];

    testWidgets('is announced, read, put right and saved', (tester) async {
      final answer = Completer<List<WorkItem>?>();
      final syllabus = FakeSyllabus()..answer = () => answer.future;
      final grades = _with([]);
      await _open(tester, grades: grades, syllabus: syllabus);
      await _tap(tester, find.text('Choose syllabus'));
      expect(find.textContaining('AI model'), findsOneWidget);
      expect(syllabus.reads, 0);

      await tester.tap(find.text('Choose file'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      expect(syllabus.reads, 1);
      answer.complete(found([('Midterm', 60), ('Final', 50)]));
      await tester.pumpAndSettle();

      expect(find.byType(SyllabusReview), findsOneWidget);
      expect(find.text('110% in total'), findsOneWidget);
      expect(_isOpen(tester, 'Save'), isFalse);
      expect(grades.savedWork, isEmpty);

      await _tap(tester, find.text('Final'));
      await _type(tester, _field('Weight, %'), '40');
      await _tap(tester, find.byTooltip('Save'));
      expect(find.text('100% in total'), findsOneWidget);
      await _tap(tester, find.byTooltip('Save'));

      expect(grades.savedWork.single.put.map((i) => i.weight), [60, 40]);
      expect(find.text('Final grade'), findsOneWidget);
      expect(find.byType(SyllabusReview), findsNothing);
    });

    testWidgets('leaving drops the answer', (tester) async {
      final answer = Completer<List<WorkItem>?>();
      final syllabus = FakeSyllabus()..answer = () => answer.future;
      await _open(tester, syllabus: syllabus);
      await _tap(tester, find.text('Choose syllabus'));
      await tester.tap(find.text('Choose file'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      answer.complete(found([('Midterm', 60)]));
      await tester.pumpAndSettle();
      expect(find.text('Choose syllabus'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a problem is named with a way on', (tester) async {
      final syllabus = FakeSyllabus()
        ..answer = () async =>
            throw const SyllabusImportFailure(SyllabusImportProblem.noText);
      await _open(tester, syllabus: syllabus);
      await _tap(tester, find.text('Choose syllabus'));
      await _tap(tester, find.text('Choose file'));
      expect(find.text('No readable text in this file'), findsOneWidget);
      expect(find.text('Another file'), findsOneWidget);

      syllabus.answer = () async =>
          throw const SyllabusImportFailure(SyllabusImportProblem.rateLimited);
      await _tap(tester, find.text('Another file'));
      expect(find.text('Another file'), findsNothing);
      await _tap(tester, find.text('By hand'));
      expect(find.byType(WorkForm), findsOneWidget);
      await _tap(tester, find.byTooltip('Back'));
      expect(find.byType(SyllabusImport), findsNothing);
    });

    testWidgets('a limit of the day offers no other file', (tester) async {
      final syllabus = FakeSyllabus()
        ..answer = () async =>
            throw const SyllabusImportFailure(SyllabusImportProblem.dailyLimit);
      await _open(tester, syllabus: syllabus);
      await _tap(tester, find.text('Choose syllabus'));
      await _tap(tester, find.text('Choose file'));
      expect(
        find.text('Daily limit reached, try again tomorrow'),
        findsOneWidget,
      );
      expect(find.text('Another file'), findsNothing);
      expect(find.text('By hand'), findsOneWidget);
    });

    testWidgets('a cancelled picker changes nothing', (tester) async {
      final syllabus = FakeSyllabus();
      await _open(tester, syllabus: syllabus);
      await _tap(tester, find.text('Choose syllabus'));
      await _tap(tester, find.text('Choose file'));
      expect(find.text('Choose file'), findsOneWidget);
    });
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('every step fits 320 pt in $language', (tester) async {
      final l10n = lookupAppLocalizations(Locale(language));
      final syllabus = FakeSyllabus()
        ..answer = () async => throw const SyllabusImportFailure(
          SyllabusImportProblem.rateLimited,
        );
      Future<void> open(FakeGrades grades) => _open(
        tester,
        grades: grades,
        syllabus: syllabus,
        language: language,
        textScale: 1.3,
        size: const Size(320, 640),
      );
      void fits(String step) =>
          expect(tester.takeException(), isNull, reason: step);

      await open(_with([]));
      fits('empty');
      await _tap(tester, find.text(l10n.syllabusChoose));
      fits('notice');
      await _tap(tester, find.text(l10n.syllabusFile));
      fits('problem');
      await _tap(tester, find.text(l10n.workByHand));
      fits('form');

      await tester.pumpWidget(const SizedBox());
      await open(
        _with([('Laboratory reports and final presentation', 60, 91.25)]),
      );
      fits('list');
      await _tap(tester, find.textContaining('Laboratory'));
      fits('mark');
    });
  }

  test('a letter without points stands above the marks', () {
    final result = GradesOverview.of(
      gradus.Transcript(
        semesters: [gradus.Semester(id: 'fall', name: 'Fall')],
        courses: [
          gradedCourse('a', letter: 'IP', work: [('Quiz', 20, 90)]),
        ],
      ),
    ).courseResult('a')!;
    expect((result.letter, result.percentage), ('IP', 90));
  });
}
