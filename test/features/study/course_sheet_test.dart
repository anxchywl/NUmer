import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/study/course_grade.dart';
import 'package:numer_app/features/study/course_sheet.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../time_zones/session_storage.dart';
import 'study_fakes.dart';

StudyState _state() => StudyState(
  courses: [
    studyCourse('a', name: 'Algebra'),
    studyCourse('old', name: 'Calculus I'),
  ],
);

FakeGrades _grades() => grades(
  current: [gradedCourse('a')],
  earlier: [gradedCourse('old', semester: 'spring', letter: 'B+')],
)..halves.addAll({'a': CourseHalf.time, 'old': CourseHalf.time});

Future<void> _openLetters(WidgetTester tester, [String icon = 'Grade']) async {
  await tester.tap(find.byTooltip(icon));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Final grade'));
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  StudyState state, {
  int course = 0,
  FakeGrades? grades,
  bool hasGpa = true,
  String language = 'en',
  Brightness brightness = Brightness.light,
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  await pumpStudy(
    tester,
    state,
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => openCourseSheet(context, state.courses[course]),
          child: const Text('open'),
        ),
      ),
    ),
    grades: grades ?? _grades(),
    hasGpa: hasGpa,
    language: language,
    brightness: brightness,
    textScale: textScale,
    size: size,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

bool _isEnabled(WidgetTester tester, String tooltip) =>
    tester
        .widgetList<NumerIconAction>(find.byType(NumerIconAction))
        .singleWhere((action) => action.tooltip == tooltip)
        .onPressed !=
    null;

const _actions = ['Grade', 'Edit course', 'Delete'];

void main() {
  useSessionStorage();

  testWidgets('a course opens as a pop-up with its timer only', (tester) async {
    await _open(tester, _state());

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Stopwatch').hitTestable(), findsOneWidget);
    expect(find.text('This week'), findsNothing);
    for (final action in _actions) {
      expect(_isEnabled(tester, action), isTrue, reason: action);
    }
    for (final label in ['hours', 'minutes', 'seconds']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
  });

  testWidgets('a letter completes the course and its removal opens it', (
    tester,
  ) async {
    await _open(tester, _state());
    await _openLetters(tester);
    expect(find.text('Stopwatch').hitTestable(), findsNothing);

    await tester.tap(find.text('A-'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('3.67'), findsOneWidget);
    final name = tester.getCenter(find.text('Algebra').last).dx;
    expect(tester.getCenter(find.byTooltip('Edit course')).dx, lessThan(name));
    expect(tester.getCenter(find.byTooltip('Delete')).dx, greaterThan(name));
    expect(find.text('Stopwatch').hitTestable(), findsNothing);

    await tester.tap(find.text('Remove grade'));
    await tester.pumpAndSettle();
    expect(find.text('Add assignment'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
  });

  testWidgets('the arrow leaves the letters without a change', (tester) async {
    await _open(tester, _state(), course: 1);
    expect(find.text('B+'), findsOneWidget);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('B+'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('a refused letter says so and keeps the letters', (tester) async {
    final grades = _grades()..answer = GradeSaved.stillSyncing;
    await _open(tester, _state(), grades: grades);
    await _openLetters(tester);
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Still syncing'), findsOneWidget);
    expect(find.byType(GradeLetters), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('any letter can be chosen above marked work', (tester) async {
    final marked = grades(
      current: [
        gradedCourse('a', work: [('Final', 50, 91)]),
      ],
    )..halves['a'] = CourseHalf.time;
    await _open(tester, _state(), grades: marked);
    await _openLetters(tester, 'Grade, A-');

    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.byType(GradeLetters), findsNothing);
    expect(find.byTooltip('Timer'), findsNothing);
    expect(find.text('B'), findsNWidgets(2));
    expect(find.text('Final'), findsOneWidget);
    expect(find.textContaining('91%'), findsOneWidget);
  });

  testWidgets('a fully marked course is completed without a tap', (
    tester,
  ) async {
    final marked = grades(
      current: [
        gradedCourse('a', work: [('Final', 50, 100), ('Mid', 50, 70)]),
      ],
    )..halves['a'] = CourseHalf.time;
    await _open(tester, _state(), grades: marked);

    expect(find.byTooltip('Timer'), findsNothing);
    expect(find.text('Completed, 85%'), findsOneWidget);
    expect(find.text('Assignments'), findsOneWidget);
    expect(find.text('Final'), findsOneWidget);
    expect(find.text('Mid'), findsOneWidget);
    expect(find.text('B+'), findsNWidgets(2));
    expect(find.text('Add'), findsNothing);

    // only a score taken back opens it again
    await tester.tap(find.text('Final grade'));
    await tester.pumpAndSettle();
    expect(find.byType(GradeLetters), findsOneWidget);
    expect(find.text('Remove grade'), findsNothing);
  });

  testWidgets('an incomplete keeps the timer and can be removed', (
    tester,
  ) async {
    await _open(tester, _state());
    await _openLetters(tester);
    expect(find.text('Remove grade'), findsNothing);
    await tester.tap(find.text('I'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsNothing);
    await tester.tap(find.byTooltip('Timer'));
    await tester.pumpAndSettle();
    expect(find.text('Stopwatch').hitTestable(), findsOneWidget);

    await _openLetters(tester, 'Grade, I');
    await tester.tap(find.text('Remove grade'));
    await tester.pumpAndSettle();
    expect(find.text('Add assignment'), findsOneWidget);
  });

  testWidgets('a course without credits asks for them first', (tester) async {
    final state = _state()
      ..courses = [studyCourse('a', name: 'Algebra', credits: null)];
    await _open(tester, state);
    await tester.tap(find.byTooltip('Grade'));
    await tester.pumpAndSettle();

    expect(find.text('Add credits first'), findsOneWidget);
    expect(find.text('Edit course'), findsWidgets);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('grades are not offered while it runs or gpa is hidden', (
    tester,
  ) async {
    await _open(tester, _state(), course: 1, hasGpa: false);
    expect(find.byTooltip('Grade'), findsNothing);
    expect(find.text('Stopwatch').hitTestable(), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final state = _state()..stopwatchRunning = {'old': true};
    await _open(tester, state, course: 1);
    expect(find.text('Completed'), findsNothing);
    expect(find.byTooltip('Grade'), findsNothing);
  });

  testWidgets('a running course cannot be changed', (tester) async {
    final state = _state()..stopwatchRunning = {'a': true};
    await _open(tester, state);

    for (final action in _actions) {
      expect(_isEnabled(tester, action), isFalse, reason: action);
    }

    state.change(() => state.stopwatchRunning = {'old': true});
    await tester.pumpAndSettle();
    expect(_isEnabled(tester, 'Delete'), isTrue);
  });

  testWidgets('the edit form hides the course once it is saved', (
    tester,
  ) async {
    final state = _state();
    await _open(tester, state);
    expect(find.byTooltip('Hide from leaderboards'), findsNothing);
    await tester.tap(find.byTooltip('Edit course'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(state.updated, isEmpty);
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(state.updated.single.hiddenFromLeaderboard, isTrue);
  });

  testWidgets('the weekly goal opens in the sheet and keeps the form', (
    tester,
  ) async {
    final state = _state();
    await _open(tester, state);
    await tester.tap(find.byTooltip('Edit course'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Topology');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('More credits'));
    await tester.pumpAndSettle();
    final credits = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.semanticsLabel)
        .nonNulls
        .single;

    await tester.tap(find.text('Weekly goal'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(8);
    await tester.pump();
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();

    expect(state.hours, {'a': 8});
    expect(find.text('Topology'), findsOneWidget);
    expect(find.bySemanticsLabel(credits), findsOneWidget);
    expect(find.text('8 h'), findsOneWidget);
    expect(state.updated, isEmpty);

    // back from the goal changes nothing
    await tester.tap(find.text('Weekly goal'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(state.updated.single.name, 'Topology');
    expect(state.hours, {'a': 8});
  });

  testWidgets('the pop-up keeps its height in every mode', (tester) async {
    await _open(tester, _state());
    final before = tester.getRect(find.byType(CourseTimerCard));
    for (final mode in ['Stopwatch', 'Pomodoro', 'Timer']) {
      await tester.tap(find.text(mode));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.getRect(find.byType(CourseTimerCard)), before);
      }
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the bin deletes after the question and leaves', (tester) async {
    final state = _state();
    await _open(tester, state);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(state.removed, ['a']);
    expect(find.byType(CourseSheet), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a course deleted elsewhere closes its form', (tester) async {
    final state = _state();
    await _open(tester, state);
    await tester.tap(find.byTooltip('Edit course'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);

    state.change(() => state.courses = [state.courses.last]);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(CourseSheet), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  for (final language in ['ru', 'kk']) {
    testWidgets('a long name fits 320 pt in $language', (tester) async {
      await addStudy(tester, 'a', daysAgo(1), minutes: 95);
      final state = _state()
        ..courses = [
          studyCourse('a', name: 'Programming Principles and Methods II'),
        ];
      await _open(
        tester,
        state,
        language: language,
        brightness: Brightness.dark,
        textScale: 1.3,
        size: const Size(320, 700),
      );

      expect(tester.takeException(), isNull);
    });
  }

  test('a goal of a course is never read from another', () {
    final state = _state()..hours['a'] = 3;

    expect(weeklyGoalHours(state, state.courses.first), 3);
    expect(weeklyGoalHours(state, state.courses.last), 12);
  });
}
