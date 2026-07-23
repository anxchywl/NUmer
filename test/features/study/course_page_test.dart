import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/study/course_page.dart';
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
  current: [gradedCourse('a', letter: 'A')],
  earlier: [gradedCourse('old', semester: 'spring', letter: 'B+')],
);

Future<void> _open(
  WidgetTester tester,
  StudyState state, {
  int course = 0,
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
          onPressed: () => openCoursePage(context, state.courses[course]),
          child: const Text('open'),
        ),
      ),
    ),
    grades: _grades(),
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

const _actions = ['Hide from Leaderboard', 'Edit course', 'Delete'];

void main() {
  useSessionStorage();

  testWidgets('a current course has its timer, grades and week', (
    tester,
  ) async {
    await _open(tester, _state());

    expect(find.byType(CourseTimerCard), findsOneWidget);
    expect(find.byType(CourseGradesSection), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('of 12 h'), findsOneWidget);
    expect(find.text('No sessions yet'), findsOneWidget);
    for (final action in _actions) {
      expect(_isEnabled(tester, action), isTrue, reason: action);
    }
  });

  testWidgets('without the gpa module there are no grades', (tester) async {
    await _open(tester, _state(), course: 1, hasGpa: false);

    expect(find.byType(CourseGradesSection), findsNothing);
    // no grades, no earlier semester either
    expect(find.byType(CourseTimerCard), findsOneWidget);
  });

  testWidgets('an earlier course has no timer and no goal', (tester) async {
    await _open(tester, _state(), course: 1);

    expect(find.text('Spring 2026'), findsOneWidget);
    expect(find.byType(CourseGradesSection), findsOneWidget);
    expect(find.byType(CourseTimerCard), findsNothing);
    expect(find.text('This week'), findsNothing);
  });

  testWidgets('an earlier course that runs keeps its timer card', (
    tester,
  ) async {
    final state = _state()..stopwatchRunning = {'old': true};
    await _open(tester, state, course: 1);

    expect(find.text('Spring 2026'), findsOneWidget);
    expect(find.byType(CourseTimerCard), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('This week'), findsNothing);
    expect(_isEnabled(tester, 'Delete'), isFalse);

    state.change(() => state.stopwatchRunning = {});
    await tester.pumpAndSettle();
    expect(find.byType(CourseTimerCard), findsNothing);
    expect(_isEnabled(tester, 'Delete'), isTrue);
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

  testWidgets('the eye hides the course from the leaderboard', (tester) async {
    final state = _state();
    await _open(tester, state);

    await tester.tap(find.byTooltip('Hide from Leaderboard'));
    await tester.pumpAndSettle();

    expect(state.updated.single.hiddenFromLeaderboard, isTrue);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('the bin deletes after the question and leaves', (tester) async {
    final state = _state();
    await _open(tester, state);

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(state.removed, ['a']);
    expect(find.byType(CoursePage), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a course deleted elsewhere closes the page and its sheet', (
    tester,
  ) async {
    final state = _state();
    await _open(tester, state);
    await tester.tap(find.byTooltip('Edit course'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);

    state.change(() => state.courses = [state.courses.last]);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(CoursePage), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('see all shows every session in place', (tester) async {
    for (var day = 1; day <= 5; day++) {
      await addStudy(tester, 'a', daysAgo(day));
    }
    await addStudy(tester, 'old', daysAgo(1));
    final state = _state();
    await _open(tester, state, size: const Size(390, 1400));
    expect(find.byType(SessionRow), findsNWidgets(3));

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(find.byType(SessionRow), findsNWidgets(5));
    expect(find.text('See all'), findsNothing);
    await tester.tap(find.byType(SessionRow).first);
    await tester.pumpAndSettle();
    expect(find.text('Note'), findsOneWidget);
  });

  testWidgets('credits are set from the grades', (tester) async {
    final state = StudyState(
      courses: [studyCourse('a', name: 'Algebra', credits: null)],
    );
    await _open(tester, state);
    await tester.tap(find.text('Set credits'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('More credits'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(state.updated.single.credits, 1);
    expect(find.text('Set credits'), findsNothing);
    expect(find.text('Add grade'), findsOneWidget);
  });

  testWidgets('credits wait while the course is running', (tester) async {
    final state = StudyState(
      courses: [studyCourse('a', name: 'Algebra', credits: null)],
    )..stopwatchRunning = {'a': true};
    await pumpStudy(tester, state, CoursePage(course: state.courses.single));

    expect(find.textContaining('give this course credits'), findsOneWidget);
    expect(find.text('Set credits'), findsNothing);
  });

  testWidgets('the week, sessions and time fields are read clearly', (
    tester,
  ) async {
    final today = daysAgo(0, 0, 5);
    await addStudy(tester, 'a', today, minutes: 1);
    final state = StudyState(
      courses: [studyCourse('a', name: 'Algebra', credits: null)],
    );
    await _open(tester, state, hasGpa: false);

    expect(find.bySemanticsLabel('1 min, Set a weekly goal'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^Today, \S*0?0:05.*, 1 min$')),
      findsOneWidget,
    );
    for (final label in ['hours', 'minutes', 'seconds']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
  });

  testWidgets('the timer keeps what was typed while out of sight', (
    tester,
  ) async {
    for (var day = 1; day <= 12; day++) {
      await addStudy(tester, 'a', daysAgo(day));
    }
    await _open(tester, _state(), size: const Size(390, 700));
    await tester.enterText(find.byType(TextField).at(1), '25');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('See all'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    final page = find.byType(CustomScrollView);
    await tester.drag(page, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('25'), findsNothing);
    await tester.drag(page, const Offset(0, 4000));
    await tester.pumpAndSettle();

    expect(find.text('25'), findsOneWidget);
  });

  testWidgets('the week opens the goal', (tester) async {
    await _open(tester, _state());

    await tester.tap(find.text('of 12 h'));
    await tester.pumpAndSettle();

    expect(find.text('Weekly goal'), findsOneWidget);
  });

  testWidgets('a course without credits offers a goal', (tester) async {
    final state = _state()..courses = [studyCourse('a', credits: null)];
    await _open(tester, state);

    await tester.tap(find.text('Set a weekly goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(state.hours, {'a': 6});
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
      expect(find.byType(SessionRow, skipOffstage: false), findsWidgets);
    });
  }

  test('a goal of a course is never read from another', () {
    final state = _state()..hours['a'] = 3;

    expect(weeklyGoalHours(state, state.courses.first), 3);
    expect(weeklyGoalHours(state, state.courses.last), 12);
  });
}
