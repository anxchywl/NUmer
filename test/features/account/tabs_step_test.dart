import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_ui/numer_ui.dart';

import 'settings_fakes.dart';

Future<void> _open(
  WidgetTester tester, {
  String language = 'en',
  String title = 'Tabs',
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  await pumpSettings(
    tester,
    const SettingsScreen(),
    language: language,
    textScale: textScale,
    size: size,
  );
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

List<String> _bar(WidgetTester tester) => [
  for (final item in tester.widget<NumerTabBar>(find.byType(NumerTabBar)).items)
    item.label,
];

Finder _row(String tab) => find.descendant(
  of: find.byType(ReorderableListView),
  matching: find.text(tab),
);

Switch _switchOf(WidgetTester tester, int index) =>
    tester.widget(find.byType(Switch).at(index));

void main() {
  testWidgets('switching a tab off takes it from the bar, down to three', (
    tester,
  ) async {
    await _open(tester);
    expect(_bar(tester), ['Home', 'Habits', 'Study', 'Groups', 'Campus']);
    for (final tab in ['Habits', 'Campus', 'Study']) {
      await tester.tap(_row(tab));
      await tester.pumpAndSettle();
    }
    expect(_bar(tester), ['Home', 'Study', 'Groups']);
    expect(_switchOf(tester, 2).onChanged, isNull);
    expect(_switchOf(tester, 1).onChanged, isNotNull);

    await tester.tap(_row('Campus'));
    await tester.pumpAndSettle();
    expect(_bar(tester), ['Home', 'Study', 'Groups', 'Campus']);
  });

  testWidgets('a tab is dragged by its handle', (tester) async {
    await _open(tester);
    final drag = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle_rounded).at(2)),
    );
    for (var i = 0; i < 6; i++) {
      await drag.moveBy(const Offset(0, -25));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(_bar(tester).first, 'Study');
  });

  for (final (language, title) in [('ru', 'Вкладки'), ('kk', 'Қойындылар')]) {
    testWidgets('it fits a small phone with large text in $language', (
      tester,
    ) async {
      await _open(
        tester,
        language: language,
        title: title,
        textScale: 1.6,
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
