import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/grid/home_grid_controller.dart';
import 'package:numer_app/features/home/grid/home_tile_badge.dart';
import 'package:numer_app/features/home/grid/home_tile_surface.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/shared/widgets/tab_swipe_lock.dart';
import 'package:provider/provider.dart';

import '../home_harness.dart';

const _hold = Duration(milliseconds: 550);

// editing jiggles forever, so nothing ever settles
Future<void> _wait(WidgetTester tester, [int tenths = 10]) async {
  for (var i = 0; i < tenths; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _drag(TestGesture finger, WidgetTester tester, Offset by) async {
  for (var i = 0; i < 10; i++) {
    await finger.moveBy(by / 10);
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views
        .cast<TestFlutterView>()
        .first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(view.reset);
  });

  testWidgets('holding a tile opens its menu without editing', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);

    await tester.longPress(find.text('habits small'));
    await tester.pumpAndSettle();

    expect(home.grid(tester).isMenuOpen, isTrue);
    expect(home.grid(tester).isEditing, isFalse);
    expect(find.text('Remove'), findsOneWidget);
    // the hold is not a tap
    expect(home.opened, isEmpty);
  });

  testWidgets('a size in the menu resizes and is stored', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);
    await tester.longPress(find.text('habits small'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();

    expect(home.layout.tiles('u1')[1].size, HomeWidgetSize.large);
    expect(find.text('habits large'), findsOneWidget);
    expect(home.grid(tester).isMenuOpen, isFalse);
  });

  testWidgets('remove asks first', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);

    for (final (answer, left) in [('Cancel', 4), ('Remove', 3)]) {
      await tester.longPress(find.text('habits small'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(answer).last);
      await tester.pumpAndSettle();
      expect(home.kinds, hasLength(left));
    }
    expect(find.text('habits small'), findsNothing);
  });

  testWidgets('holding on and moving drags the tile to a new place', (
    tester,
  ) async {
    final home = HomeHarness();
    await home.pump(tester);
    final changes = <HomeGridChange>[];
    home.grid(tester).events.listen((event) => changes.add(event.change));

    final finger = await tester.startGesture(home.tile(tester, 2).center);
    await tester.pump(_hold);
    await _drag(finger, tester, const Offset(-190, 0));
    await _wait(tester, 4);
    expect(home.grid(tester).heldId, 2);
    // stored only when the finger lets go
    expect(home.kinds.first, 'today');
    await finger.up();
    await _wait(tester);

    expect(home.kinds, ['habits', 'today', 'upcoming', 'week']);
    expect(home.grid(tester).isEditing, isTrue);
    expect(changes, [
      HomeGridChange.editing,
      HomeGridChange.lifted,
      HomeGridChange.dropped,
    ]);
    expect(home.tile(tester, 2).left, lessThan(home.tile(tester, 1).left));
  });

  testWidgets('a drag does not rebuild the faces', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);
    home.grid(tester).enterEdit();
    await _wait(tester);
    final before = Map.of(home.faceBuilds);

    final finger = await tester.startGesture(home.tile(tester, 1).center);
    await _drag(finger, tester, const Offset(100, 200));
    await _wait(tester);
    await finger.up();
    await _wait(tester);

    expect(home.faceBuilds, before);
  });

  testWidgets('a sideways drag moves the tile, not the tabs', (tester) async {
    final home = HomeHarness();
    final pages = PageController();
    final lock = TabSwipeLock();
    addTearDown(pages.dispose);
    addTearDown(lock.dispose);
    await home.pump(
      tester,
      wrap: (screen) => ChangeNotifierProvider<TabSwipeLock?>.value(
        value: lock,
        child: PageView(
          controller: pages,
          children: [screen, const SizedBox()],
        ),
      ),
    );

    final finger = await tester.startGesture(home.tile(tester, 2).center);
    await tester.pump(_hold);
    expect(lock.isLocked, isTrue);
    await _drag(finger, tester, const Offset(-250, 0));
    expect(pages.offset, 0);
    expect(home.grid(tester).heldId, 2);
    await finger.up();
    await _wait(tester);
    expect(lock.isLocked, isFalse);
  });

  testWidgets('a drag to the lower edge scrolls the page', (tester) async {
    final home = HomeHarness();
    await home.pump(
      tester,
      stored: {
        'home_layout_v1_u1':
            '[${[for (var i = 1; i <= 4; i++) '{"id":$i,"kind":"week","size":"large"}'].join(',')}]',
      },
    );
    home.grid(tester).enterEdit();
    await _wait(tester);

    final finger = await tester.startGesture(const Offset(195, 400));
    await _drag(finger, tester, const Offset(0, 400));
    await _wait(tester);
    final scrolled = home.grid(tester).viewport.offset;
    await finger.up();
    await _wait(tester);

    expect(scrolled, greaterThan(200));
  });

  testWidgets('a short drag outside editing scrolls the page', (tester) async {
    final home = HomeHarness();
    tester.view.physicalSize = const Size(390, 600);
    await home.pump(tester);

    await tester.drag(find.text('habits small'), const Offset(0, -150));
    await tester.pumpAndSettle();

    expect(home.grid(tester).viewport.offset, greaterThan(50));
    expect(home.grid(tester).isEditing, isFalse);
  });

  testWidgets('empty space and done leave editing, a hold starts it', (
    tester,
  ) async {
    final home = HomeHarness();
    await home.pump(tester);
    final grid = home.grid(tester);

    await tester.longPressAt(const Offset(195, 800));
    await _wait(tester);
    expect(grid.isEditing, isTrue);
    expect(find.byType(HomeTileBadge), findsNWidgets(4));

    await tester.tapAt(const Offset(195, 800));
    await _wait(tester);
    expect(grid.isEditing, isFalse);

    grid.enterEdit();
    await _wait(tester);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(grid.isEditing, isFalse);
  });

  testWidgets('faces take no taps while editing, a tap opens the menu', (
    tester,
  ) async {
    final home = HomeHarness();
    await home.pump(tester);
    home.grid(tester).enterEdit();
    await _wait(tester);

    await tester.tapAt(home.tile(tester, 1).center);
    await _wait(tester);

    expect(home.opened, isEmpty);
    expect(home.grid(tester).menuId, 1);
  });

  testWidgets('back closes the menu, then editing', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);
    final grid = home.grid(tester)
      ..enterEdit()
      ..openMenu(1);
    await _wait(tester);

    await tester.binding.handlePopRoute();
    await _wait(tester);
    expect((grid.isMenuOpen, grid.isEditing), (false, true));

    await tester.binding.handlePopRoute();
    await _wait(tester);
    expect(grid.isEditing, isFalse);
  });

  testWidgets('nothing jiggles with reduced motion', (tester) async {
    final home = HomeHarness();
    await home.pump(tester, reduceMotion: true);
    home.grid(tester).enterEdit();
    // settles only when no ticker runs
    await tester.pumpAndSettle();

    expect(home.grid(tester).jiggle.isTicking, isFalse);
  });

  testWidgets('leaving the page ends editing', (tester) async {
    final home = HomeHarness();
    final pages = PageController();
    addTearDown(pages.dispose);
    await home.pump(
      tester,
      wrap: (screen) => PageView(
        controller: pages,
        children: [
          _KeptAlive(child: screen),
          const SizedBox(),
        ],
      ),
    );
    final grid = home.grid(tester)..enterEdit();
    await _wait(tester);

    pages.jumpToPage(1);
    await tester.pumpAndSettle();

    expect(grid.isEditing, isFalse);
    expect(grid.jiggle.isTicking, isFalse);
  });

  testWidgets('every edit is a semantics action', (tester) async {
    final handle = tester.ensureSemantics();
    final home = HomeHarness();
    await home.pump(tester);
    final node = tester.getSemantics(find.bySemanticsLabel(RegExp('^Habits')));
    final labels = [
      for (final id in node.getSemanticsData().customSemanticsActionIds!)
        // the hint of the long press is listed without a label
        ?CustomSemanticsAction.getAction(id)!.label,
    ];
    expect(
      labels,
      unorderedEquals([
        'Move earlier',
        'Move later',
        'Medium',
        'Large',
        'Remove',
      ]),
    );

    tester.semantics.customAction(
      find.semantics.byLabel(RegExp('^Habits')),
      const CustomSemanticsAction(label: 'Move earlier'),
    );
    await tester.pumpAndSettle();
    expect(home.kinds.first, 'habits');

    tester.semantics.longPress(find.semantics.byLabel(RegExp('^Habits')));
    await tester.pumpAndSettle();
    expect(home.grid(tester).isMenuOpen, isTrue);
    handle.dispose();
  });

  testWidgets('arrow keys move the focused tile', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);
    home.grid(tester).enterEdit();
    await _wait(tester);
    Focus.of(tester.element(find.byType(HomeTileSurface).first)).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await _wait(tester);

    expect(home.kinds.take(2), ['habits', 'today']);
  });

  testWidgets('another account ends a drag and shows its own tiles', (
    tester,
  ) async {
    final home = HomeHarness();
    final lock = TabSwipeLock();
    addTearDown(lock.dispose);
    await home.pump(
      tester,
      stored: {'home_layout_v1_u2': '[{"id":1,"kind":"news","size":"small"}]'},
      wrap: (screen) => ChangeNotifierProvider<TabSwipeLock?>.value(
        value: lock,
        child: ListenableBuilder(listenable: lock, builder: (_, _) => screen),
      ),
    );
    final finger = await tester.startGesture(home.tile(tester, 2).center);
    await tester.pump(_hold);
    await _drag(finger, tester, const Offset(-190, 0));

    home.auth.switchTo('u2');
    await _wait(tester);
    await finger.up();
    await _wait(tester);

    expect(tester.takeException(), isNull);
    expect(lock.isLocked, isFalse);
    expect(home.grid(tester).isEditing, isFalse);
    expect(find.text('news small'), findsOneWidget);
    expect(find.text('today small'), findsNothing);
    // the interrupted drag wrote nothing
    expect(home.kinds.first, 'today');
  });

  testWidgets('home can go away in the middle of a drag', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);
    final finger = await tester.startGesture(home.tile(tester, 1).center);
    await tester.pump(_hold);
    await _drag(finger, tester, const Offset(60, 60));

    await tester.pumpWidget(const SizedBox());
    await finger.up();

    expect(find.byType(HomeScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _KeptAlive extends StatefulWidget {
  const _KeptAlive({required this.child});

  final Widget child;

  @override
  State<_KeptAlive> createState() => _KeptAliveState();
}

class _KeptAliveState extends State<_KeptAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
