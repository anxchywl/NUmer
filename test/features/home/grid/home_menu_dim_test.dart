import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/semantics.dart';

import '../home_harness.dart';

Future<HomeHarness> _withMenu(WidgetTester tester) async {
  phoneSize(tester);
  final home = HomeHarness();
  await home.pump(tester);
  await tester.longPress(find.text('habits small'));
  await waitHome(tester);
  expect(home.grid(tester).isMenuOpen, isTrue);
  return home;
}

void main() {
  testWidgets('a tap on the raised tile only closes its menu', (tester) async {
    final home = await _withMenu(tester);
    await tester.tapAt(home.tile(tester, 2).center);
    await waitHome(tester);
    expect(home.grid(tester).isMenuOpen, isFalse);
    expect(home.opened, isEmpty);

    // and opens its page again after that
    await tester.tapAt(home.tile(tester, 2).center);
    await waitHome(tester);
    expect(home.opened, ['habits']);
  });

  testWidgets('a tap on the raised tile closes its menu while editing', (
    tester,
  ) async {
    phoneSize(tester);
    final home = HomeHarness();
    await home.pump(tester);
    final grid = home.grid(tester)..enterEdit();
    await waitHome(tester);
    await tester.tapAt(home.tile(tester, 2).center);
    await waitHome(tester);
    expect(grid.isMenuOpen, isTrue);

    await tester.tapAt(home.tile(tester, 2).center);
    await waitHome(tester);
    expect(grid.isMenuOpen, isFalse);
    expect(grid.isEditing, isTrue);
  });

  testWidgets('"Edit Home" under the dim does not start editing', (
    tester,
  ) async {
    final home = await _withMenu(tester);
    await tester.tapAt(tester.getCenter(find.text('Edit Home')));
    await waitHome(tester);
    expect(home.grid(tester).isEditing, isFalse);
    expect(home.grid(tester).isMenuOpen, isFalse);

    await tester.tap(find.text('Edit Home'));
    await waitHome(tester);
    expect(home.grid(tester).isEditing, isTrue);
  });

  testWidgets('a screen reader can dismiss the menu', (tester) async {
    final semantics = tester.ensureSemantics();
    final home = await _withMenu(tester);
    // the menu is all that is left to read, with its tile
    expect(find.semantics.byLabel('Remove'), findsOne);
    expect(find.semantics.byLabel('Edit Home'), findsNothing);
    final menu = find.semantics.byAction(SemanticsAction.dismiss);
    expect(menu, findsOne);
    tester.semantics.performAction(menu, SemanticsAction.dismiss);
    await waitHome(tester);
    expect(home.grid(tester).isMenuOpen, isFalse);
    semantics.dispose();
  });
}
