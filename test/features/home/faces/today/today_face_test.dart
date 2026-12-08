import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/home/faces/parts/face_ring.dart';
import 'package:numer_app/features/home/faces/today/session_clock.dart';
import 'package:numer_app/features/home/faces/today/today_face.dart';
import 'package:numer_app/features/home/faces/today/today_face_data.dart';
import 'package:numer_app/features/home/faces/today/today_face_view.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../../../gradus/grades_screen_fakes.dart';
import '../../home_fakes.dart';
import '../face_harness.dart';

class _State extends FakeState {
  _State({super.courses, this.seconds = const {}});

  Map<String, int> seconds;
  Duration elapsed = Duration.zero;
  int dayChecks = 0;

  @override
  bool isHydrated = true;
  @override
  int todaySecondsFor(String id) => seconds[id] ?? 0;
  @override
  double? goalHoursForCourse(String id) => null;
  @override
  Duration currentElapsedStopwatch(String id) => elapsed;

  @override
  void refreshDay() => dayChecks++;

  void changed() => notifyListeners();
}

TodayFaceData _day(List<int> minutes, {int goal = 7200}) => TodayFaceData(
  studied: [
    for (final (index, value) in minutes.indexed)
      TodayCourse(
        id: '$index',
        name: 'Course $index',
        color: Colors.blue,
        seconds: value * 60,
      ),
  ],
  goalSeconds: goal,
  hasCourses: true,
);

void main() {
  final calls = FaceCalls();
  setUp(calls.opened.clear);

  Future<void> pump(
    WidgetTester tester,
    _State state, [
    HomeWidgetSize size = HomeWidgetSize.medium,
    FakeGrades? grades,
  ]) => pumpFace(
    tester,
    TodayFace(size: size, actions: calls.actions()),
    providers: [
      ChangeNotifierProvider<AppState>.value(value: state),
      ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
      ...gradeProviders(grades: grades),
    ],
  );

  test('arcs share the ring by time and stay inside it', () {
    final arcs = _day([60, 30]).arcs.values.toList();
    expect(arcs.first.sweep, greaterThan(arcs.last.sweep));
    expect(arcs.last.start, greaterThan(arcs.first.start + arcs.first.sweep));

    final over = _day([200, 1]).arcs.values;
    expect(over.every((arc) => arc.sweep >= 0), isTrue);
    expect(over.last.start + over.last.sweep, lessThan(1));
    expect(_day([]).arcs, isEmpty);
  });

  test('clock shows hours only when there are any', () {
    expect(formatClock(const Duration(minutes: 4, seconds: 9)), '04:09');
    expect(formatClock(const Duration(hours: 1, seconds: 9)), '1:00:09');
    expect(formatClock(const Duration(seconds: -2)), '00:00');
  });

  testWidgets('lists courses with time and leaves out deleted ones', (
    tester,
  ) async {
    final state = _State(
      courses: [course('a', 'Algebra'), course('b', 'Biology')],
      seconds: {'a': 1800, 'gone': 7200},
    );
    await pump(tester, state);
    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('Biology'), findsNothing);
    expect(todayFaceDataOf(state).totalSeconds, 1800);
  });

  testWidgets('a completed course asks for no more time', (tester) async {
    final state = _State(
      courses: [course('a', 'Algebra'), course('b', 'Biology')],
      seconds: {'a': 1800},
    );
    int goal() => tester
        .widget<TodayFaceView>(find.byType(TodayFaceView))
        .data
        .goalSeconds;
    await pump(tester, state);
    final both = goal();
    await tester.pumpWidget(const SizedBox());

    final grades = FakeGrades(
      gradus.Transcript(
        semesters: [gradus.Semester(id: 'fall', name: 'Fall', position: 1)],
        courses: [gradedCourse('a', letter: 'A')],
      ),
    );
    await pump(tester, state, HomeWidgetSize.medium, grades);
    expect(goal(), closeTo(both / 2, 1));
    expect(find.text('Algebra'), findsOneWidget);
  });

  testWidgets('only the current semester counts, also in the goal', (
    tester,
  ) async {
    final state = _State(
      courses: [course('a', 'Algebra'), course('b', 'Biology')],
      seconds: {'a': 1800, 'b': 600},
    );
    TodayFaceData shown() =>
        tester.widget<TodayFaceView>(find.byType(TodayFaceView)).data;
    await pump(tester, state);
    final both = shown();
    expect(both.totalSeconds, 2400);
    await tester.pumpWidget(const SizedBox());

    await pump(tester, state, HomeWidgetSize.medium, twoSemesters('a', 'b'));
    expect(shown().totalSeconds, 1800);
    expect(shown().goalSeconds, closeTo(both.goalSeconds / 2, 1));
  });

  testWidgets('a night asleep asks the state for the new day', (tester) async {
    var now = DateTime(2026, 12, 2, 23);
    final state = _State();
    await pumpFace(
      tester,
      TodayFace(
        size: HomeWidgetSize.small,
        actions: calls.actions(),
        now: () => now,
      ),
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
        ...gradeProviders(),
      ],
    );
    now = DateTime(2026, 12, 3, 8);
    for (final to in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(to);
    }
    expect(state.dayChecks, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('keeps the last numbers while home fades at sign out', (
    tester,
  ) async {
    final state = _State(
      courses: [course('a', 'Algebra')],
      seconds: {'a': 1800},
    );
    await pump(tester, state);
    state
      ..isHydrated = false
      ..seconds = {}
      ..changed();
    await tester.pump();
    expect(find.text('Algebra'), findsOneWidget);
  });

  testWidgets('a running session ticks and adds no button', (tester) async {
    final state = _State(courses: [course('a', 'Algebra')])
      ..stopwatchRunning = {'a': true}
      ..elapsed = const Duration(seconds: 59);
    await pump(tester, state);
    expect(find.text('Algebra, now'), findsOneWidget);
    expect(find.text('00:59'), findsOneWidget);
    state.elapsed = const Duration(seconds: 60);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('01:00'), findsOneWidget);
    expect(find.byType(ButtonStyleButton), findsNothing);
    expect(find.byType(IconButton), findsNothing);

    state
      ..stopwatchRunning = {}
      ..changed();
    await tester.pump();
    expect(find.byType(SessionClock), findsNothing);
  });

  testWidgets('says why it is empty', (tester) async {
    await pump(tester, _State());
    expect(find.text('No courses yet'), findsOneWidget);
    await pump(tester, _State(courses: [course('a', 'Algebra')]));
    expect(find.text('No study yet today'), findsOneWidget);
  });

  testWidgets('the tile and its parts open study', (tester) async {
    await pump(
      tester,
      _State(courses: [course('a', 'Algebra')], seconds: {'a': 60}),
    );
    await tester.tap(find.byType(FaceRing));
    await tester.tap(find.text('Algebra'));
    await tester.tapAt(
      tester.getTopLeft(find.byType(NumerPressable).first) + const Offset(5, 5),
    );
    expect(calls.opened, ['study', 'study', 'study']);
  });

  testWidgets('the ring grows, and is full at once with reduce motion', (
    tester,
  ) async {
    double sweep() =>
        tester.widget<FaceRing>(find.byType(FaceRing)).arcs.single.sweep;
    final face = TodayFaceView(data: _day([60]), size: HomeWidgetSize.small);
    await pumpFace(tester, face);
    final full = sweep();
    expect(full, closeTo(0.5, 0.05));
    await tester.pumpWidget(const SizedBox());
    await pumpFace(tester, face, reduceMotion: false);
    expect(sweep(), lessThan(full / 4));
    await tester.pumpAndSettle();
    expect(sweep(), closeTo(full, 0.001));
  });

  for (final size in HomeWidgetSize.values) {
    testWidgets('fits at ${size.name}', (tester) async {
      final session = TodaySession(
        courseName: 'Introduction to Mathematical Analysis',
        shown: () => const Duration(hours: 10, minutes: 1),
      );
      await expectFits(
        tester,
        (l10n) => TodayFaceView(data: todayExample(l10n), size: size),
      );
      await expectFits(
        tester,
        (l10n) => TodayFaceView(
          size: size,
          data: TodayFaceData(
            studied: _day([605, 604, 603, 90]).studied,
            goalSeconds: 5400,
            hasCourses: true,
            session: session,
          ),
        ),
      );
    });
  }

  testWidgets('course names lose their bracketed part', (tester) async {
    final state = _State(
      courses: [course('a', 'Algebra (MATH 101)')],
      seconds: {'a': 60},
    );
    expect(
      todayFaceDataOf(state).studied.single.name,
      courseNameWithoutParentheses('Algebra (MATH 101)'),
    );
  });
}
