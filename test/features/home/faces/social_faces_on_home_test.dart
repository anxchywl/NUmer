import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/home/faces/gpa/gpa_course_strip.dart';
import 'package:numer_app/features/home/faces/group/nudge_button.dart';
import 'package:numer_app/features/home/faces/home_face.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/news/news.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../news/news_fakes.dart';
import '../home_fakes.dart';
import '../home_harness.dart';
import 'group_fakes.dart';

const _hold = Duration(milliseconds: 550);

class _Grades extends ChangeNotifier implements GradesStore {
  @override
  GradesOverview overview(String uid) => GradesOverview(
    cgpa: 3.3,
    current: SemesterResult(
      id: 's',
      name: 'Fall 2026',
      gpa: 3.42,
      credits: 54,
      courses: [
        for (var i = 0; i < 9; i++)
          CourseResult(
            id: '$i',
            name: 'Course$i',
            code: '',
            credits: 6,
            letter: 'B',
            points: 3,
          ),
      ],
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Case {
  const _Case(this.kind, this.size, this.target, this.opened);

  final HomeWidgetKind kind;
  final HomeWidgetSize size;

  // a part inside the tile that reacts on its own
  final Finder Function() target;
  final String opened;
}

final _cases = [
  for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large])
    _Case(HomeWidgetKind.gpa, size, () => find.text('Course1'), 'gpa'),
  _Case(
    HomeWidgetKind.gpa,
    HomeWidgetSize.small,
    () => find.text('Fall 2026'),
    'gpa',
  ),
  for (final size in HomeWidgetSize.values)
    _Case(HomeWidgetKind.group, size, () => find.text('Group g1'), 'groups'),
  for (final size in HomeWidgetSize.values)
    _Case(HomeWidgetKind.news, size, () => find.text('Exams'), 'news'),
];

void main() {
  setUpAll(initializeDateFormatting);

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views
        .cast<TestFlutterView>()
        .first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(view.reset);
  });

  late HomeHarness home;
  late FakeGroups groups;

  Future<void> pump(
    WidgetTester tester,
    HomeWidgetKind kind,
    HomeWidgetSize size, {
    Widget Function(Widget home)? around,
  }) async {
    home = HomeHarness(
      state: FakeState(),
      feed: FakeFeed(
        items: [announcement('Exams'), announcement('Second')],
        fetchedAt: DateTime.now(),
      ),
    );
    groups = FakeGroups();
    await home.pump(
      tester,
      stored: {
        'home_layout_v1_u1': jsonEncode([
          {'id': 1, 'kind': kind.name, 'size': size.name},
        ]),
      },
      face: (kind, size) =>
          HomeFace(kind: kind, size: size, actions: home.actions),
      wrap: (screen) => MultiProvider(
        providers: [
          Provider<GroupService>.value(value: groups),
          ChangeNotifierProvider<GradesStore>(create: (_) => _Grades()),
          ChangeNotifierProvider<NewsReadStore>(
            create: (_) => NewsReadStore(_prefs),
          ),
        ],
        child: around?.call(screen) ?? screen,
      ),
    );
    await tester.pump();
    groups.memberships.add([membership('g1')]);
    await tester.pump();
    await tester.pump();
    groups.stats.add(
      statistics([
        member('a', 90),
        member('u1', 80),
        member('b', 70),
        member('x', 0),
      ]),
    );
    // the finger pokes forever, so nothing here can settle
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // the scale of every pressable in the tile, 1 at rest
  Iterable<double> scales(WidgetTester tester) => tester
      .widgetList<Transform>(
        find.descendant(
          of: find.descendant(
            of: find.byType(HomeFace),
            matching: find.byType(NumerPressable),
          ),
          matching: find.byType(Transform),
        ),
      )
      .map((transform) => transform.transform.storage[0]);

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  for (final it in _cases) {
    final name = '${it.kind.name} ${it.size.name}';

    testWidgets('$name opens on a tap', (tester) async {
      await pump(tester, it.kind, it.size);
      await tester.tap(it.target());
      await wait(tester);
      if (it.kind == HomeWidgetKind.news) {
        expect(find.byType(HomeFace), findsNothing);
        expect(_prefs.getStringList('home_news_read_v1_u1'), ['Exams']);
      } else {
        expect(home.opened, [it.opened]);
      }
      await close(tester);
    });

    testWidgets('$name held opens the menu and is let go', (tester) async {
      await pump(tester, it.kind, it.size);
      final finger = await tester.startGesture(tester.getCenter(it.target()));
      await tester.pump(_hold);
      await wait(tester);
      expect(home.grid(tester).isMenuOpen, isTrue);
      expect(scales(tester), everyElement(closeTo(1, 0.001)));
      await finger.up();
      await wait(tester);
      expect(home.opened, isEmpty);
      expect(scales(tester), everyElement(closeTo(1, 0.001)));
      await close(tester);
    });

    testWidgets('$name ignores taps while home is edited', (tester) async {
      await pump(tester, it.kind, it.size);
      home.grid(tester).enterEdit();
      await wait(tester);
      await tester.tap(it.target(), warnIfMissed: false);
      await wait(tester);
      expect(home.opened, isEmpty);
      expect(find.byType(NewsScreen), findsNothing);
      expect(it.target(), findsOneWidget);
      await close(tester);
    });
  }

  testWidgets('done and the finger answer on home, not while editing', (
    tester,
  ) async {
    await pump(tester, HomeWidgetKind.news, HomeWidgetSize.medium);
    final done = find.descendant(
      of: find.byType(HomeFace),
      matching: find.text('Done'),
    );
    await tester.tap(done);
    await wait(tester);
    expect(find.text('Second'), findsOneWidget);
    home.grid(tester).enterEdit();
    await wait(tester);
    await tester.tap(done, warnIfMissed: false);
    await wait(tester);
    expect(find.text('Second'), findsOneWidget);
    await close(tester);

    await pump(tester, HomeWidgetKind.group, HomeWidgetSize.large);
    home.grid(tester).enterEdit();
    await wait(tester);
    await tester.tap(find.byType(NudgeButton), warnIfMissed: false);
    await wait(tester);
    expect(groups.nudged, isEmpty);
    home.grid(tester).leaveEdit();
    await wait(tester);
    await tester.tap(find.byType(NudgeButton));
    await wait(tester);
    expect(groups.nudged, ['x']);
    expect(home.opened, isEmpty);
    await close(tester);
  });

  testWidgets('the courses scroll without moving the tile or the tabs', (
    tester,
  ) async {
    for (final size in [HomeWidgetSize.medium, HomeWidgetSize.large]) {
      final pages = PageController();
      addTearDown(pages.dispose);
      await pump(
        tester,
        HomeWidgetKind.gpa,
        size,
        around: (screen) =>
            PageView(controller: pages, children: [screen, const SizedBox()]),
      );
      final at = home.tile(tester, 1);
      final strip = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(GpaStrip),
          matching: find.byType(Scrollable),
        ),
      );
      // slow enough that the hold would have run out under the finger
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Course1')),
      );
      for (var i = 0; i < 12; i++) {
        await finger.moveBy(const Offset(-10, 0));
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(home.grid(tester).heldId, isNull);
      expect(strip.position.pixels, greaterThan(50));
      await finger.up();
      await wait(tester);
      expect(home.grid(tester).isMenuOpen, isFalse);
      expect(home.grid(tester).isEditing, isFalse);
      expect(home.tile(tester, 1), at);
      expect(pages.page, 0);
      expect(home.opened, isEmpty);
      await close(tester);
    }
  });
}

late SharedPreferences _prefs;
