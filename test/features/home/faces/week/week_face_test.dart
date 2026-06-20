import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/data/sync_service.dart';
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
import '../../home_fakes.dart';
import '../face_harness.dart';

class _State extends FakeState {
  _State({super.courses});

  @override
  WeekStart weekStart = WeekStart.monday;
  List<int> days = List.filled(91, 0);
  int reads = 0;

  @override
  Future<List<Map<String, int>>> dailySeries(DateTime start, int days) async {
    reads++;
    return [
      for (final seconds in this.days) {'math': seconds, 'gone': 9999},
    ];
  }

  void changed() => notifyListeners();
}

class _StoredState extends FakeState {
  _StoredState(this.weekStart) : super(courses: [course('math', 'Math')]);

  @override
  final WeekStart weekStart;

  @override
  Future<List<Map<String, int>>> dailySeries(DateTime start, int days) =>
      Storage.dailySeries(start, days);
}

WeekFaceData _weeks(List<int> lastDays, {int? today}) => WeekFaceData(
  start: DateTime(2026, 9, 7),
  days: [...List.filled(91 - lastDays.length, 0), ...lastDays],
  today: today ?? 90,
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
  ]) async {
    await pumpFace(
      tester,
      WeekFace(size: size, actions: calls.actions()),
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<SyncService>.value(value: sync),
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
      final (start, end) = rangeBounds(
        now.startOfDay,
        Range.week,
        0,
        weekStart,
      );
      final stats = await loadBucketsForRange(
        start,
        end,
        Range.week,
        state.courses,
      );
      expect(face.total, stats.totalSeconds);
      expect(face.thisWeek, [for (final b in stats.buckets) b.totalSeconds]);
      expect(face.start.addDays(face.today), now.startOfDay);
      expect(face.topCourse?.seconds, face.total);
    });
  }

  test('best day is the first of the longest, none without study', () {
    expect(_weeks([0, 60, 0, 60, 0, 0, 0]).bestDay, 1);
    final idle = _weeks([600, 0, 0, 0, 0, 0, 0, 0]);
    expect(idle.bestDay, isNull);
    expect(idle.isFresh, isFalse);
    expect(idle.difference, -600);
  });

  testWidgets('compares with last week', (tester) async {
    Future<void> shows(List<int> days, String text) async {
      final size = HomeWidgetSize.large;
      await pumpFace(tester, WeekFaceView(data: _weeks(days), size: size));
      expect(find.text(text), findsOneWidget);
    }

    const rest = [0, 0, 0, 0, 0, 0];
    await shows([
      600,
      ...rest,
      3600,
      ...rest,
    ], 'Up 50\u00a0min on\u00a0last\u00a0week');
    await shows([
      3600,
      ...rest,
      600,
      ...rest,
    ], '50\u00a0min less than\u00a0last\u00a0week');
    await shows([600, ...rest, 630, ...rest], 'Same as last week');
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

  for (final size in HomeWidgetSize.values) {
    testWidgets('fits at ${size.name}', (tester) async {
      final long = WeekFaceData(
        start: DateTime(2026, 9, 7),
        days: List.filled(91, 36540),
        today: 86,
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
