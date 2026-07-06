import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/features/home/grid/home_grid_controller.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/home/home_dim.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'shell_fakes.dart';

final _bar = find.byType(NumerTabBar);

HomeGridController _grid(WidgetTester tester) =>
    tester.state<HomeScreenState>(find.byType(HomeScreen)).anchors.controller;

double _dimOnBar(WidgetTester tester) => tester
    .widget<ColoredBox>(
      find.descendant(
        of: find.descendant(
          of: find.byType(HomeMenuBarDim),
          matching: find.byType(HomeDim),
        ),
        matching: find.byType(ColoredBox),
      ),
    )
    .color
    .a;

Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('the tab bar dims with home and only closes the menu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final config = AppConfigService(
      prefs: await SharedPreferences.getInstance(),
      fetch: () async => null,
      build: 10,
    );
    final semantics = tester.ensureSemantics();
    await pumpShell(tester, config);
    await _wait(tester);
    expect(_dimOnBar(tester), 0);

    final grid = _grid(tester)..openMenu(1);
    await _wait(tester);
    expect(_dimOnBar(tester), closeTo(0.2, 0.01));
    expect(find.semantics.byLabel('Study'), findsNothing);

    final study = tester.getCenter(
      find.descendant(of: _bar, matching: find.text('Study')),
    );
    await tester.tapAt(study);
    await _wait(tester);
    expect(grid.isMenuOpen, isFalse);
    expect(_dimOnBar(tester), 0);
    expect(tester.widget<NumerTabBar>(_bar).currentIndex, 0);

    await tester.tapAt(study);
    await _wait(tester);
    expect(tester.widget<NumerTabBar>(_bar).currentIndex, 2);
    semantics.dispose();
  });
}
