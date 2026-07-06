import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/shared/widgets/tab_swipe_lock.dart';
import 'package:provider/provider.dart';

import '../home_harness.dart';

const _withGpa = {
  'home_layout_v1_u1':
      '[{"id":1,"kind":"gpa","size":"small"},'
      '{"id":2,"kind":"habits","size":"small"}]',
};

Future<TestGesture> _drag(
  WidgetTester tester,
  HomeHarness home,
  int id,
  Offset by,
) async {
  final finger = await tester.startGesture(home.tile(tester, id).center);
  for (var i = 0; i < 20; i++) {
    await finger.moveBy(by / 20);
    await tester.pump(const Duration(milliseconds: 16));
  }
  return finger;
}

void main() {
  for (final (name, id, by, order) in [
    (
      'a medium tile lifted and put back changes nothing',
      3,
      const Offset(0, 12),
      ['today', 'habits', 'upcoming', 'week'],
    ),
    (
      'a medium tile dropped on the row of another takes its place',
      4,
      const Offset(0, -184),
      ['today', 'habits', 'week', 'upcoming'],
    ),
  ]) {
    testWidgets(name, (tester) async {
      phoneSize(tester);
      final home = HomeHarness();
      await home.pump(tester);
      home.grid(tester).enterEdit();
      await waitHome(tester);
      final height = home.grid(tester).height;

      final finger = await _drag(tester, home, id, by);
      await waitHome(tester, 6);
      await finger.up();
      await waitHome(tester);

      expect(home.kinds, order);
      expect(home.grid(tester).height, height);
    });
  }

  testWidgets('a drop right after reaching a place counts', (tester) async {
    phoneSize(tester);
    final home = HomeHarness();
    await home.pump(tester);
    home.grid(tester).enterEdit();
    await waitHome(tester);

    final finger = await _drag(tester, home, 2, const Offset(-190, 0));
    await finger.up();
    await waitHome(tester);

    expect(home.kinds, ['habits', 'today', 'upcoming', 'week']);
  });

  testWidgets('a held tile whose module is hidden lets go', (tester) async {
    phoneSize(tester);
    final lock = TabSwipeLock();
    addTearDown(lock.dispose);
    final home = HomeHarness();
    await home.pump(
      tester,
      stored: _withGpa,
      wrap: (screen) => ChangeNotifierProvider<TabSwipeLock?>.value(
        value: lock,
        child: screen,
      ),
    );
    final grid = home.grid(tester)..enterEdit();
    await waitHome(tester);
    final finger = await _drag(tester, home, 1, const Offset(20, 20));
    expect(grid.heldId, 1);

    grid.bind(uid: 'u1', hidden: {HomeWidgetKind.gpa}, reduced: false);
    await finger.moveBy(const Offset(20, 20));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(grid.heldId, isNull);
    expect(grid.drag.isActive, isFalse);

    await finger.up();
    await tester.pump();
    expect(tester.takeException(), isNull);

    // the next tile can be picked up and the tabs can be swiped after it
    final next = await _drag(tester, home, 2, const Offset(20, 20));
    expect(grid.heldId, 2);
    await next.up();
    grid.leaveEdit();
    await waitHome(tester);
    expect(lock.isLocked, isFalse);
    expect(home.kinds, ['gpa', 'habits']);
  });

  testWidgets('a menu closes with its tile', (tester) async {
    phoneSize(tester);
    final home = HomeHarness();
    await home.pump(tester, stored: _withGpa);
    final grid = home.grid(tester)..openMenu(1);
    await waitHome(tester);
    expect(grid.menuShow.value, 1);

    grid.bind(uid: 'u1', hidden: {HomeWidgetKind.gpa}, reduced: false);
    await waitHome(tester, 2);
    expect(grid.isMenuOpen, isFalse);
    expect(grid.menuShow.value, 0);
    expect(tester.takeException(), isNull);
  });
}
