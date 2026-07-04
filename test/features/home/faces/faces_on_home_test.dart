import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/features/home/faces/home_face.dart';
import 'package:numer_app/features/home/faces/week/week_heat.dart';
import 'package:numer_app/features/home/grid/home_grid_packing.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_ui/numer_ui.dart';

import '../home_fakes.dart';
import '../home_harness.dart';
import '../../../time_zones/session_storage.dart';
import 'face_harness.dart';

const _kinds = [
  HomeWidgetKind.today,
  HomeWidgetKind.habits,
  HomeWidgetKind.upcoming,
  HomeWidgetKind.week,
];

class _State extends FakeState {
  _State() : super(courses: [course('math', 'Calculus')]);

  @override
  bool get isHydrated => true;
  @override
  int todaySecondsFor(String id) => 5400;
  @override
  int todayTotalSeconds() => 5400;

  @override
  Future<List<Map<String, int>>> dailySeries(DateTime start, int days) async =>
      [
        for (var day = 0; day < days; day++) {'math': day % 5 * 1800},
      ];

  @override
  Future<Map<String, int>> secondsByCourseBetween(
    DateTime startLocal,
    DateTime endLocal,
  ) async => {'math': 7200};
}

class _Home {
  _Home(this.tester, this.size);

  final WidgetTester tester;
  final HomeWidgetSize size;
  final harness = HomeHarness(state: _State());

  Future<void> open({
    double width = 390,
    Locale locale = const Locale('en'),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 2400);
    addTearDown(tester.view.reset);
    await initializeDateFormatting();
    await tester.runAsync(loadRoboto);
    await harness.pump(
      tester,
      locale: locale,
      face: (kind, size) =>
          HomeFace(kind: kind, size: size, actions: harness.actions),
      stored: {
        'home_layout_v1_u1':
            '[${[for (final (index, kind) in _kinds.indexed) '{"id":$index,"kind":"${kind.name}","size":"${size.name}"}'].join(',')}]',
      },
    );
    final soon = DateTime.now().add(const Duration(hours: 2));
    for (final id in ['a', 'b']) {
      await harness.upcoming.put(
        'u1',
        UpcomingItem(
          id: id,
          moduleId: 'clavis',
          kind: UpcomingKind.pianoBooking,
          title: 'Practice room',
          startsAt: soon,
          route: '/piano',
        ),
      );
    }
    harness.habits.emit([habit('Read'), habit('Water', target: 8)]);
    await wait();
  }

  // the edit mode never settles
  Future<void> wait([int tenths = 12]) async {
    for (var i = 0; i < tenths; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder face(HomeWidgetKind kind) => find.byWidgetPredicate(
    (widget) => widget is HomeFace && widget.kind == kind,
  );

  // the tile itself, then everything on it that reacts to a finger
  List<Offset> spots(HomeWidgetKind kind) => [
    tester.getTopLeft(face(kind)) + const Offset(6, 60),
    for (final type in [NumerPressable, WeekHeat])
      for (final part
          in find
              .descendant(of: face(kind), matching: find.byType(type))
              .evaluate()
              .skip(type == NumerPressable ? 1 : 0))
        tester.getCenter(find.byElementPredicate((e) => e == part)),
  ];

  // how far the most pressed part is from its rest
  double get pressed {
    var most = 0.0;
    for (final element
        in find
            .descendant(
              of: find.byType(NumerPressable),
              matching: find.byType(Transform),
            )
            .evaluate()) {
      final scale = (element.widget as Transform).transform.storage[0];
      if ((1 - scale).abs() > most) most = (1 - scale).abs();
    }
    for (final element
        in find
            .descendant(
              of: find.byType(WeekHeat),
              matching: find.byType(CustomPaint),
            )
            .evaluate()) {
      final painter = (element.widget as CustomPaint).painter as dynamic;
      // ignore: avoid_dynamic_calls
      final press = painter.press.value as double;
      if (press.abs() > most) most = press.abs();
    }
    return most;
  }
}

void main() {
  useSessionStorage();

  for (final size in HomeWidgetSize.values) {
    testWidgets('a hold on any part of a ${size.name} tile lets go of it', (
      tester,
    ) async {
      final home = _Home(tester, size);
      await home.open();
      final grid = home.harness.grid(tester);
      for (final kind in _kinds) {
        for (final spot in home.spots(kind)) {
          final finger = await tester.startGesture(spot);
          await home.wait(3);
          expect(home.pressed, greaterThan(0.01), reason: '$kind $spot');
          await home.wait(9);
          expect(grid.isMenuOpen, isTrue, reason: '$kind $spot');
          expect(home.pressed, lessThan(0.005), reason: '$kind $spot');
          await finger.up();
          await home.wait();
          expect(home.pressed, lessThan(0.005), reason: '$kind $spot');
          grid.closeMenu();
          await home.wait();
        }
      }
      expect(home.harness.opened, isEmpty);
      expect(home.harness.upcomingOpened, isEmpty);
    });

    testWidgets('editing ignores taps on a ${size.name} tile', (tester) async {
      final home = _Home(tester, size);
      await home.open();
      home.harness.grid(tester).enterEdit();
      await home.wait();
      for (final kind in _kinds) {
        for (final spot in home.spots(kind)) {
          await tester.tapAt(spot);
          await home.wait(3);
          expect(home.pressed, lessThan(0.005), reason: '$kind $spot');
          home.harness.grid(tester).closeMenu();
          await home.wait(3);
        }
      }
      expect(tester.takeException(), isNull);
      expect(home.harness.opened, isEmpty);
      expect(home.harness.upcomingOpened, isEmpty);
    });

    for (final (width, locale) in const [(320.0, 'ru'), (430.0, 'kk')]) {
      testWidgets('${size.name} tiles fill a ${width.toInt()} point phone', (
        tester,
      ) async {
        final home = _Home(tester, size);
        await home.open(width: width, locale: Locale(locale));
        expect(tester.takeException(), isNull);

        final scale = (width - HomeGrid.side * 2) / HomeGrid.width;
        for (final (id, kind) in _kinds.indexed) {
          final shown = tester.getRect(home.face(kind));
          expect(shown.width, closeTo(homeTileSize(size).width * scale, 0.5));
          expect(shown.height, closeTo(homeTileSize(size).height * scale, 0.5));
          expect(home.harness.tile(tester, id).width, closeTo(shown.width, 1));
        }

        for (final (kind, opens) in const [
          (HomeWidgetKind.today, 'study'),
          (HomeWidgetKind.habits, 'habits'),
          (HomeWidgetKind.week, 'study'),
        ]) {
          home.harness.opened.clear();
          await tester.tapAt(home.spots(kind).first);
          await home.wait(5);
          expect(home.harness.opened, [opens], reason: '$kind');
        }
        await tester.tapAt(tester.getCenter(find.text('Practice room').first));
        await home.wait(5);
        expect(home.harness.upcomingOpened, hasLength(1));
      });
    }
  }
}
