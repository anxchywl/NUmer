import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/courses/widgets/credits_pill.dart';
import 'package:numer_app/shared/widgets/progress_bar.dart';

import '../../time_zones/session_storage.dart';
import '../study/study_fakes.dart';

StudyState _state({ProgressView goals = ProgressView.week}) => StudyState(
  goals: goals,
  courses: [
    studyCourse('a', name: 'Algebra'),
    studyCourse('b', name: 'Biology'),
    studyCourse('c', name: 'Chemistry', credits: null),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  StudyState state, {
  List<Course>? opened,
  Set<String> hidden = const {},
  String language = 'en',
  double textScale = 1,
  Size size = const Size(390, 844),
}) => pumpStudy(
  tester,
  state,
  Scaffold(
    body: CustomScrollView(
      slivers: [
        CourseListSliver(
          hidden: hidden,
          letterOf: (id) => id == 'a' ? 'A-' : null,
          onOpenCourse: (course) => opened?.add(course),
        ),
      ],
    ),
  ),
  language: language,
  textScale: textScale,
  size: size,
);

Future<void> _drag(WidgetTester tester, String from, String to) async {
  final start = tester.getCenter(find.text(from));
  final end = tester.getCenter(find.text(to));
  final gesture = await tester.startGesture(start);
  await tester.pump(kLongPressTimeout + kPressTimeout);
  for (var step = 0; step < 10; step++) {
    await gesture.moveBy(Offset(0, (end.dy - start.dy + 30) / 10));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  useSessionStorage();

  testWidgets('a row shows its day, week, credits and letter', (tester) async {
    final today = daysAgo(0, 0, 0);
    await addStudy(tester, 'a', today, minutes: 80);
    await _pump(tester, _state());

    expect(
      find.text('Studied today 1\u00a0h\u00a020\u00a0min'),
      findsOneWidget,
    );
    expect(
      find.text('1\u00a0h\u00a020\u00a0min of 12\u00a0h this week'),
      findsOneWidget,
    );
    expect(find.text('Not studied today'), findsNWidgets(2));
    expect(find.text('6 credits'), findsNWidgets(2));
    expect(find.text('A-'), findsOneWidget);
    // a course without credits has no goal
    expect(find.byType(ProgressBar), findsNWidgets(2));
  });

  testWidgets('both settings off leave the name and the letter', (
    tester,
  ) async {
    final state = _state(goals: ProgressView.off)
      ..homeSummaryRange = HomeSummaryRange.off;
    await _pump(tester, state);

    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('A-'), findsOneWidget);
    expect(find.textContaining('tudied'), findsNothing);
    expect(find.byType(ProgressBar), findsNothing);
    expect(find.byType(CreditsPill), findsNothing);
    expect(state.reads, 0);
  });

  testWidgets('the day setting counts today against a seventh', (tester) async {
    final state = _state(goals: ProgressView.day)
      ..hours['a'] = 14
      ..studiedSeconds = 3600;
    await _pump(tester, state);

    expect(find.text('1\u00a0h of 2\u00a0h today'), findsOneWidget);
  });

  testWidgets('a new session shows without another read per row', (
    tester,
  ) async {
    final state = _state();
    await _pump(tester, state);
    final before = state.reads;

    await tester.runAsync(
      () => Storage.addSession(
        courseId: 'b',
        startLocal: daysAgo(0, 0, 0),
        endLocal: daysAgo(0, 1, 0),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Studied today 1\u00a0h'), findsOneWidget);
    expect(state.reads - before, lessThanOrEqualTo(4));
  });

  testWidgets('tapping a row opens its course', (tester) async {
    final opened = <Course>[];
    await _pump(tester, _state(), opened: opened);

    await tester.tap(find.text('Algebra'));
    await tester.pumpAndSettle();

    expect(opened.single.id, 'a');
  });

  testWidgets('the credits open the weekly goal and not the course', (
    tester,
  ) async {
    final opened = <Course>[];
    final state = _state();
    await _pump(tester, state, opened: opened);

    await tester.tap(find.byType(CreditsPill).first);
    await tester.pumpAndSettle();
    expect(find.text('Weekly goal'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(state.hours, {'a': 12});
  });

  for (final dx in [500.0, -500.0]) {
    testWidgets('a swipe by $dx deletes after the question', (tester) async {
      final state = _state();
      await _pump(tester, state);

      await tester.drag(find.text('Algebra'), Offset(dx, 0));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(state.removed, isEmpty);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(state.removed, ['a']);
      expect(find.text('Algebra'), findsNothing);
    });
  }

  testWidgets('a dismissed question brings the row back', (tester) async {
    final state = _state();
    await _pump(tester, state);
    final place = tester.getTopLeft(find.text('Algebra'));

    await tester.drag(find.text('Algebra'), const Offset(500, 0));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(state.removed, isEmpty);
    expect(tester.getTopLeft(find.text('Algebra')), place);
  });

  testWidgets('a short swipe asks nothing', (tester) async {
    await _pump(tester, _state());

    await tester.drag(find.text('Algebra'), const Offset(100, 0));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('hold and drag reorders the courses', (tester) async {
    final state = _state();
    await _pump(tester, state);

    await _drag(tester, 'Algebra', 'Biology');

    expect([for (final c in state.courses) c.id], ['b', 'a', 'c']);
  });

  testWidgets('a hidden course is left out and keeps its place', (
    tester,
  ) async {
    final state = _state();
    await _pump(tester, state, hidden: {'b'});
    expect(find.text('Biology'), findsNothing);

    await _drag(tester, 'Algebra', 'Chemistry');

    expect([for (final c in state.courses) c.id], ['b', 'c', 'a']);
  });

  for (final language in ['ru', 'kk']) {
    testWidgets('long names and large text fit 320 pt in $language', (
      tester,
    ) async {
      final state = _state()
        ..courses = [
          studyCourse('a', name: 'Programming Principles and Methods II'),
          studyCourse('b', name: 'Воспроизводимость экспериментов'),
        ];
      await _pump(
        tester,
        state,
        language: language,
        textScale: 1.3,
        size: const Size(320, 700),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(CreditsPill), findsNWidgets(2));
    });
  }
}
