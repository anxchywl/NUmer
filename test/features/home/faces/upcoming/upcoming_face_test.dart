import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/home/faces/upcoming/upcoming_face.dart';
import 'package:numer_app/features/home/faces/upcoming/upcoming_face_data.dart';
import 'package:numer_app/features/home/faces/upcoming/upcoming_face_view.dart';
import 'package:numer_app/features/home/faces/upcoming/upcoming_week.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../home_fakes.dart';
import '../face_harness.dart';

DateTime _now = DateTime(2026, 11, 30, 12);

UpcomingItem _item(
  String id,
  DateTime start, {
  bool isEvent = false,
  String? title,
}) => UpcomingItem(
  id: id,
  moduleId: isEvent ? 'events' : 'clavis',
  kind: isEvent ? UpcomingKind.eventReminder : UpcomingKind.pianoBooking,
  title: title ?? id,
  startsAt: start.toUtc(),
  route: '/$id',
);

void main() {
  final calls = FaceCalls();
  late UpcomingStore store;
  setUp(() async {
    calls.opened.clear();
    _now = DateTime(2026, 11, 30, 12);
    SharedPreferences.setMockInitialValues({});
    store = UpcomingStore(
      await SharedPreferences.getInstance(),
      cancelNotification: (_) async {},
      now: () => _now,
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    HomeWidgetSize size = HomeWidgetSize.large,
    Set<String> openable = const {'clavis', 'events'},
  }) => pumpFace(
    tester,
    UpcomingFace(
      size: size,
      actions: calls.actions(openableModules: openable),
      now: () => _now,
    ),
    providers: [
      ChangeNotifierProvider<UpcomingStore>.value(value: store),
      ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
    ],
  );

  Future<void> passes(WidgetTester tester, Duration time) async {
    _now = _now.add(time);
    await tester.pump(time);
  }

  test('minutes are shown in the last hour only and never reach zero', () {
    int? minutes(Duration left) => UpcomingFaceData(
      items: [_item('a', _now.add(left))],
      now: _now,
    ).minutesLeft;
    expect(minutes(const Duration(minutes: 61)), isNull);
    expect(minutes(const Duration(minutes: 60)), 60);
    expect(minutes(const Duration(minutes: 34, seconds: 1)), 35);
    expect(minutes(Duration.zero), 1);
  });

  testWidgets('counts down by itself and drops what has started', (
    tester,
  ) async {
    await store.put('u1', _item('a', _now.add(const Duration(minutes: 62))));
    await pump(tester, size: HomeWidgetSize.small);
    expect(find.text('13:02'), findsOneWidget);

    await passes(tester, const Duration(minutes: 2, milliseconds: 60));
    expect(find.text('13:02'), findsNothing);
    await passes(tester, const Duration(minutes: 1));
    expect(find.text('59'), findsOneWidget);
    for (var minute = 0; minute < 59; minute++) {
      await passes(tester, const Duration(minutes: 1));
    }
    expect(find.text('Nothing planned'), findsOneWidget);
  });

  testWidgets('follows the store', (tester) async {
    await pump(tester);
    expect(find.text('Nothing planned this week'), findsOneWidget);
    await store.put('u1', _item('a', DateTime(2026, 12, 1, 9)));
    await tester.pump();
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('Nothing else planned'), findsOneWidget);
    await store.clear('u1');
    await tester.pump();
    expect(find.text('Nothing planned this week'), findsOneWidget);
  });

  testWidgets('a cancelled event says so until its start', (tester) async {
    final event = _item(
      'Jazz',
      _now.add(const Duration(hours: 2)),
      isEvent: true,
    );
    await store.put('u1', event);
    for (final size in HomeWidgetSize.values) {
      await store.put('u1', event);
      await pump(tester, size: size);
      expect(find.text('Event'), findsOneWidget);

      await store.put('u1', event.cancelled());
      await tester.pump();
      expect(find.text('Jazz'), findsOneWidget);
      expect(find.text('Event'), findsNothing);
      expect(find.text('Cancelled'), findsOneWidget);
    }
  });

  testWidgets('a cancelled event does not count down', (tester) async {
    final event = _item(
      'Jazz',
      _now.add(const Duration(minutes: 30)),
      isEvent: true,
    );
    await store.put('u1', event.cancelled());
    await pump(tester, size: HomeWidgetSize.large);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Starting soon'), findsNothing);
  });

  testWidgets('names a day once and counts the rest', (tester) async {
    for (final (id, day, hour) in [
      ('a', 1, 9),
      ('b', 1, 12),
      ('c', 2, 9),
      ('d', 4, 9),
    ]) {
      await store.put('u1', _item(id, DateTime(2026, 12, day, hour)));
    }
    await pump(tester);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Wed, Dec 2'), findsOneWidget);
    expect(find.text('+1 more'), findsOneWidget);
    await pump(tester, size: HomeWidgetSize.medium);
    expect(find.text('+2 more'), findsOneWidget);
  });

  testWidgets('the days and what is hidden open what the tile opens', (
    tester,
  ) async {
    for (var hour = 9; hour < 15; hour++) {
      await store.put('u1', _item('$hour', DateTime(2026, 12, 1, hour)));
    }
    for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large]) {
      await pump(tester, size: size);
      await tester.tap(find.textContaining('more'));
    }
    await tester.tap(find.text('Mon'));
    expect(calls.opened, ['clavis:9', 'clavis:9', 'clavis:9']);
  });

  testWidgets('a row opens its module only when it is there', (tester) async {
    await store.put('u1', _item('a', DateTime(2026, 12, 1, 9)));
    await store.put('u1', _item('b', DateTime(2026, 12, 1, 10), isEvent: true));
    await pump(tester, openable: {'events'});
    await tester.tap(find.text('a'));
    await tester.tap(find.text('b'));
    expect(calls.opened, ['events:b']);

    calls.opened.clear();
    await pump(tester, openable: {'events'}, size: HomeWidgetSize.small);
    await tester.tap(find.text('a'), warnIfMissed: false);
    expect(calls.opened, isEmpty);
    await pump(tester, size: HomeWidgetSize.small);
    await tester.tap(find.text('a'));
    expect(calls.opened, ['clavis:a']);
  });

  testWidgets('an empty tile says so in its middle, without a title', (
    tester,
  ) async {
    for (final size in [HomeWidgetSize.small, HomeWidgetSize.medium]) {
      await pump(tester, size: size);
      expect(find.text('Upcoming'), findsNothing);
      final tile = tester.getRect(find.byType(UpcomingFaceView));
      final text = tester.getCenter(find.text('Nothing planned'));
      final week = find.byType(UpcomingWeek);
      final foot = week.evaluate().isEmpty
          ? tile.bottom
          : tester.getRect(week).top;
      expect(text.dx, closeTo(tile.center.dx, 1));
      expect(text.dy, closeTo((tile.top + foot) / 2, 1));
    }
  });

  testWidgets('an empty tile opens the events, or else the piano room', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final size in HomeWidgetSize.values) {
      await pump(tester, size: size, openable: {'clavis'});
      await tester.tap(find.textContaining('Nothing planned'));
      expect(calls.opened, ['clavis:']);
      expect(
        find.bySemanticsLabel(RegExp('Nothing planned.*Piano room')),
        findsOneWidget,
      );
      calls.opened.clear();
    }
    semantics.dispose();
    for (final size in HomeWidgetSize.values) {
      await pump(tester, size: size);
      expect(find.text('Browse events'), findsNothing);
      await tester.tap(find.textContaining('Nothing planned'));
    }
    expect(calls.opened, ['events:', 'events:', 'events:']);
  });

  for (final size in HomeWidgetSize.values) {
    testWidgets('fits at ${size.name}', (tester) async {
      const title = 'Introduction to Mathematical Analysis study group';
      final items = [
        for (var day = 0; day < 9; day++)
          _item(
            '$day',
            DateTime(2026, 11, 30 + day, 12, 50),
            isEvent: true,
            title: title,
          ),
      ];
      for (final data in [
        UpcomingFaceData(items: items, now: _now),
        UpcomingFaceData(items: items.sublist(1), now: _now),
        UpcomingFaceData(items: items.sublist(8), now: _now),
        UpcomingFaceData(items: const [], now: _now),
      ]) {
        await expectFits(
          tester,
          (_) => UpcomingFaceView(data: data, size: size, onBrowse: () {}),
        );
      }
      await expectFits(
        tester,
        (l10n) =>
            UpcomingFaceView(data: upcomingExample(l10n, _now), size: size),
      );
    });
  }
}
