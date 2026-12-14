import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/home/faces/week/week_face.dart';
import 'package:numer_app/features/home/faces/week/week_face_data.dart';
import 'package:numer_app/features/home/faces/week/week_face_loader.dart';
import 'package:numer_app/features/home/faces/week/week_face_view.dart';
import 'package:numer_app/features/home/faces/week/week_heat.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/features/stats/data/stats_loader.dart';
import 'package:numer_app/features/stats/models/stats_models.dart';
import 'package:provider/provider.dart';

import '../../../../time_zones/session_storage.dart';
import '../../../gradus/grades_screen_fakes.dart';
import '../../home_fakes.dart';
import '../face_harness.dart';

class _State extends FakeState {
  _State({super.courses});

  List<int> days = List.filled(91, 0);
  int reads = 0;

  @override
  Future<List<Map<String, int>>> dailySeries(DateTime start, int days) async {
    reads++;
    return [
      for (final seconds in this.days) {'math': seconds, 'gone': 9999},
    ];
  }

  @override
  Future<Map<String, int>> secondsByCourseBetween(
    DateTime startLocal,
    DateTime endLocal,
  ) async => {};

  void changed() => notifyListeners();
}

class _StoredState extends FakeState {
  _StoredState(WeekStart start) : super(courses: [course('math', 'Math')]) {
    weekStart = start;
  }

  @override
  Future<List<Map<String, int>>> dailySeries(DateTime start, int days) =>
      Storage.dailySeries(start, days);

  @override
  Future<Map<String, int>> secondsByCourseBetween(
    DateTime startLocal,
    DateTime endLocal,
  ) => Storage.secondsByCourseBetween(startLocal, endLocal);
}

WeekFaceData _weeks(List<int> lastDays, {int lastWeekSoFar = 0}) =>
    WeekFaceData(
      start: DateTime(2026, 9, 7),
      days: [...List.filled(91 - lastDays.length, 0), ...lastDays],
      today: 90,
      lastWeekSoFar: lastWeekSoFar,
    );

void main() {
  final calls = FaceCalls();
  final sync = FakeSync();
  setUp(() {
    calls.opened.clear();
    sync.listeners.clear();
  });
  useSessionStorage();

  Future<void> pump(
    WidgetTester tester,
    AppState state, [
    HomeWidgetSize size = HomeWidgetSize.small,
    FakeGrades? grades,
  ]) async {
    await pumpFace(
      tester,
      WeekFace(size: size, actions: calls.actions()),
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<SyncService>.value(value: sync),
        ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
        ...gradeProviders(grades: grades),
      ],
    );
    await tester.pump();
  }

  for (final weekStart in WeekStart.values) {
    test('agrees with the statistics week from ${weekStart.name}', () async {
      // a thursday
      final now = DateTime(2026, 12, 3, 15);
      for (final day in [27, 28, 29, 30]) {
        await study(DateTime(2026, 11, day, 9), minutes: day);
      }
      await study(DateTime(2026, 12, 2, 23, 30), minutes: 60);
      await Storage.addSession(
        courseId: 'gone',
        startLocal: DateTime(2026, 12, 1, 9),
        endLocal: DateTime(2026, 12, 1, 10),
        kind: 'manual',
      );
      final state = _StoredState(weekStart);

      final face = await loadWeekFace(state, now);
      final stats = await loadStats(
        range: Range.week,
        shift: 0,
        weekStart: weekStart,
        includes: {for (final course in state.courses) course.id}.contains,
        now: now,
      );
      expect(face.total, stats.total);
      expect(face.thisWeek, [for (final bar in stats.bars) bar.seconds]);
      expect(face.start.addDays(face.today), now.startOfDay);
      expect(face.topCourse?.seconds, face.total);
    });
  }

  testWidgets('counts the courses of the current semester', (tester) async {
    int week() =>
        tester.widget<WeekFaceView>(find.byType(WeekFaceView)).data.total;
    final state = _State(courses: [course('now', 'Now'), course('math', 'M')])
      ..days = List.filled(91, 60);
    await pump(tester, state);
    expect(week(), 7 * 60);
    await tester.pumpWidget(const SizedBox());

    final grades = twoSemesters('now', 'math');
    await pump(tester, state, HomeWidgetSize.small, grades);
    expect(week(), 0);
    // the figures follow a change of the semester
    await grades.placeCourse('u1', 'math', 'fall');
    await tester.pump();
    await tester.pump();
    expect(week(), 7 * 60);
    await tester.pumpWidget(const SizedBox());
  });

  test('best day is the first of the longest, none without study', () {
    expect(_weeks([0, 60, 0, 60, 0, 0, 0]).bestDay, 1);
    final idle = _weeks([600, 0, 0, 0, 0, 0, 0, 0]);
    expect(idle.bestDay, isNull);
    expect(idle.isFresh, isFalse);
    expect(idle.difference, isNull);
  });

  test('last week counts up to this weekday and time', () async {
    // a wednesday, last week is cut inside its wednesday session
    final now = DateTime(2026, 12, 9, 15);
    await study(DateTime(2026, 11, 30, 9), minutes: 40);
    await study(DateTime(2026, 12, 2, 14, 30), minutes: 60);
    await study(DateTime(2026, 12, 3, 9), minutes: 90);
    await study(DateTime(2026, 12, 7, 9), minutes: 50);
    await Storage.addSession(
      courseId: 'gone',
      startLocal: DateTime(2026, 12, 1, 9),
      endLocal: DateTime(2026, 12, 1, 10),
      kind: 'manual',
    );

    final monday = await loadWeekFace(_StoredState(WeekStart.monday), now);
    expect(monday.lastWeekSoFar, (40 + 30) * 60);
    expect(monday.difference, -20 * 60);

    // the sunday week holds the same days and one more
    await study(DateTime(2026, 11, 29, 9), minutes: 10);
    final sunday = await loadWeekFace(_StoredState(WeekStart.sunday), now);
    expect(sunday.lastWeekSoFar, (10 + 40 + 30) * 60);
  });

  test('a clock change between the weeks keeps the time of day', () async {
    // new york leaves summer time on november 1, 2026
    await study(DateTime(2026, 10, 28, 14, 30), minutes: 60);
    final face = await loadWeekFace(
      _StoredState(WeekStart.monday),
      DateTime(2026, 11, 4, 15),
    );
    expect(face.lastWeekSoFar, 30 * 60);
  });

  for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large]) {
    testWidgets('compares with this time last week at ${size.name}', (
      tester,
    ) async {
      for (final (total, lastWeek, line) in [
        (3600, 600, 'Up 50 min on this time last week'),
        (600, 3600, '50 min less than this time last week'),
        (0, 3600, '1 h less than this time last week'),
        (630, 600, 'Same as this time last week'),
        (0, 0, null),
      ]) {
        await pumpFace(
          tester,
          WeekFaceView(
            data: _weeks([
              7200,
              0,
              0,
              0,
              0,
              0,
              0,
              total,
            ], lastWeekSoFar: lastWeek),
            size: size,
            onOpen: () {},
          ),
        );
        final shown = tester
            .widgetList<Text>(find.byType(Text))
            .map((text) => text.data?.replaceAll('\u00a0', ' '));
        final label = tester
            .getSemantics(find.byType(WeekFaceView))
            .label
            .replaceAll('\u00a0', ' ');
        if (line == null) {
          expect(shown, isNot(contains(contains('last week'))));
          expect(label, isNot(contains('last week')));
        } else {
          expect(shown, contains(line));
          expect(label, contains(line));
        }
      }
    });
  }

  testWidgets('the comparison moves on with the clock', (tester) async {
    final state = _State(courses: [course('math', 'Math')]);
    await pump(tester, state);
    expect(state.reads, 1);

    await tester.pump(const Duration(minutes: 5));
    expect(state.reads, 2);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(state.reads, 3);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 10));
    expect(state.reads, 3);
  });

  testWidgets('reads storage only when something stored changed', (
    tester,
  ) async {
    final state = _State(courses: [course('math', 'Math')]);
    await pump(tester, state);
    expect(state.reads, 1);
    expect(find.text('Your week starts here'), findsOneWidget);

    state.changed();
    await tester.pump();
    expect(state.reads, 1);

    state
      ..days = [...List.filled(90, 0), 600]
      ..studiedSeconds = 600
      ..changed();
    await tester.pump();
    await tester.pump();
    expect(state.reads, 2);
    expect(find.text('10'), findsOneWidget);

    state.days = [...List.filled(90, 0), 1200];
    await sync.listeners.single();
    await tester.pump();
    expect(find.text('20'), findsOneWidget);

    state.weekStart = WeekStart.sunday;
    state.changed();
    await tester.pump();
    expect(state.reads, 4);

    await tester.runAsync(() => study(DateTime(2026, 12, 1, 9)));
    await tester.pump();
    expect(state.reads, 5);

    await tester.pumpWidget(const SizedBox());
    expect(sync.listeners, isEmpty);
  });

  testWidgets('a tap on a day opens study', (tester) async {
    await pump(
      tester,
      _State(courses: [course('math', 'Math')]),
      HomeWidgetSize.large,
    );
    await tester.tap(find.byType(WeekHeat));
    expect(calls.opened, ['study']);
  });

  test('a spot of the grid finds the day drawn there', () {
    for (final byColumn in [true, false]) {
      final layout = HeatLayout(
        firstDay: byColumn ? 0 : 49,
        cell: 19,
        radius: 6,
        pitch: const Offset(23.5, 23),
        isByColumn: byColumn,
      );
      for (var day = layout.firstDay; day < 91; day++) {
        expect(layout.dayAt(layout.rectOf(day).center), day);
      }
    }
  });

  testWidgets('a long comparison is never cut', (tester) async {
    await tester.runAsync(loadRoboto);
    for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large]) {
      for (final code in ['en', 'ru', 'kk']) {
        for (final data in [
          _weeks([45300], lastWeekSoFar: 60),
          _weeks([60], lastWeekSoFar: 45300),
        ]) {
          await pumpFace(
            tester,
            WeekFaceView(data: data, size: size),
            locale: Locale(code),
            textScale: 1.3,
          );
          expect(tester.takeException(), isNull);
          for (final text in find.byType(RichText).evaluate()) {
            final paragraph = text.renderObject! as RenderParagraph;
            expect(
              paragraph.didExceedMaxLines,
              isFalse,
              reason: '$code ${paragraph.text.toPlainText()}',
            );
          }
        }
      }
    }
  });

  for (final size in HomeWidgetSize.values) {
    testWidgets('fits at ${size.name}', (tester) async {
      final long = WeekFaceData(
        start: DateTime(2026, 9, 7),
        days: List.filled(91, 36540),
        today: 86,
        lastWeekSoFar: 0,
        topCourse: (
          name: 'Introduction to Mathematical Analysis',
          seconds: 360000,
        ),
      );
      final now = DateTime(2026, 12, 3);
      await expectFits(
        tester,
        (l10n) => WeekFaceView(data: weekExample(l10n, now), size: size),
      );
      await expectFits(tester, (_) => WeekFaceView(data: long, size: size));
      await expectFits(
        tester,
        (_) => WeekFaceView(data: _weeks([]), size: size),
      );
    });
  }
}
