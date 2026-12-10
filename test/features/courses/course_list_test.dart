import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/courses.dart';

import '../../time_zones/session_storage.dart';
import '../study/study_fakes.dart';

const _graded = (letter: 'A-', points: '3.67', isCompleted: true);

StudyState _state() => StudyState(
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
  Map<String, CourseMark> marks = const {},
  String? unmarked = 'In progress',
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
          marks: marks,
          unmarked: unmarked,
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

  testWidgets('a row shows its credits and its grade', (tester) async {
    final state = _state();
    await _pump(tester, state, marks: {'a': _graded});

    expect(find.text('6 credits'), findsNWidgets(2));
    expect(find.text('A-'), findsOneWidget);
    expect(find.text('3.67'), findsOneWidget);
    expect(find.text('In progress'), findsNWidgets(2));
    expect(
      tester
          .widgetList<AnimatedScale>(
            find.ancestor(
              of: find.byIcon(Icons.check_rounded),
              matching: find.byType(AnimatedScale),
            ),
          )
          .map((check) => check.scale),
      [1, 0, 0],
    );
    expect(
      tester.getTopLeft(find.text('6 credits').first).dy,
      greaterThan(tester.getBottomLeft(find.text('Algebra')).dy - 1),
    );
    expect(find.textContaining('tudied'), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsNothing);
    expect(state.reads, 0);
  });

  testWidgets('without grades only the name and credits are left', (
    tester,
  ) async {
    await _pump(tester, _state(), unmarked: null);

    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('In progress'), findsNothing);
  });

  testWidgets('tapping a row opens its course', (tester) async {
    final opened = <Course>[];
    await _pump(tester, _state(), opened: opened);

    await tester.tap(find.text('Algebra'));
    await tester.pumpAndSettle();

    expect(opened.single.id, 'a');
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

  testWidgets('the course that is studied now cannot be swiped away', (
    tester,
  ) async {
    final state = _state()..stopwatchRunning = {'a': true};
    await _pump(tester, state);

    await tester.drag(find.text('Algebra'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);

    await tester.drag(find.text('Biology'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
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
        marks: {'a': _graded},
        language: language,
        textScale: 1.3,
        size: const Size(320, 700),
      );

      expect(tester.takeException(), isNull);
    });
  }
}
