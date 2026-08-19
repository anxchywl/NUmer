import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/sessions/sessions.dart';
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
  current: [gradedCourse('a', letter: 'A')],
  earlier: [gradedCourse('old', semester: 'spring', letter: 'B+')],
);

Future<void> _open(
  WidgetTester tester,
  StudyState state, {
  int course = 0,
  bool hasGpa = true,
  bool isGrades = false,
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
          onPressed: () => (isGrades ? openCourseGradesSheet : openCourseSheet)(
            context,
            state.courses[course],
          ),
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

  testWidgets('a course opens as a pop-up with its timer only', (tester) async {
    await _open(tester, _state());

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(CourseTimerCard), findsOneWidget);
    expect(find.byType(CourseGradesSection), findsNothing);
    expect(find.text('This week'), findsNothing);
    for (final action in _actions) {
      expect(_isEnabled(tester, action), isTrue, reason: action);
    }
    for (final label in ['hours', 'minutes', 'seconds']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
  });

  testWidgets('from the gpa it shows the grades', (tester) async {
    await _open(tester, _state(), isGrades: true);

    expect(find.byType(CourseGradesSection), findsOneWidget);
    expect(find.byType(CourseTimerCard), findsNothing);
  });

  testWidgets('an earlier course has a timer only while it runs', (
    tester,
  ) async {
    final state = _state()..stopwatchRunning = {'old': true};
    await _open(tester, state, course: 1);
    expect(find.text('Done'), findsOneWidget);
    expect(find.byType(CourseGradesSection), findsNothing);

    state.change(() => state.stopwatchRunning = {});
    await tester.pumpAndSettle();
    expect(find.byType(CourseTimerCard), findsNothing);
    expect(find.byType(CourseGradesSection), findsOneWidget);
  });

  testWidgets('without the gpa module every course has a timer', (
    tester,
  ) async {
    await _open(tester, _state(), course: 1, hasGpa: false);

    expect(find.byType(CourseTimerCard), findsOneWidget);
  });

  testWidgets('credits wait while the course is running', (tester) async {
    final state = StudyState(
      courses: [studyCourse('a', name: 'Algebra', credits: null)],
    )..stopwatchRunning = {'a': true};
    await _open(tester, state, isGrades: true);

    expect(find.textContaining('give this course credits'), findsOneWidget);
    expect(find.text('Set credits'), findsNothing);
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
    expect(find.byType(CourseSheet), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a course deleted elsewhere closes both sheets', (tester) async {
    final state = _state();
    await _open(tester, state);
    await tester.tap(find.byTooltip('Edit course'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNWidgets(2));

    state.change(() => state.courses = [state.courses.last]);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(CourseSheet), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('credits are set from the grades', (tester) async {
    final state = StudyState(
      courses: [studyCourse('a', name: 'Algebra', credits: null)],
    );
    await _open(tester, state, isGrades: true);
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
