import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/widgets/settings/tab_board.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../../shared/sheet_focus_harness.dart';
import 'settings_fakes.dart';

const _all = ['home', 'habits', 'study', 'groups', 'campus'];

Future<void> _open(
  WidgetTester tester, {
  String language = 'en',
  String title = 'Tabs',
  double textScale = 1,
  Size size = const Size(390, 844),
}) async {
  stopMotion(tester);
  await pumpSettings(
    tester,
    const SettingsScreen(),
    language: language,
    textScale: textScale,
    size: size,
  );
  await tester.ensureVisible(find.text(title));
  await tester.pump();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

List<String> _bar(WidgetTester tester) =>
    tester.element(find.byType(TabBoard)).read<TabOrder>().shown(_all);

Finder _tab(String label) =>
    find.descendant(of: find.byType(TabBoard), matching: find.text(label));

Future<void> _drag(WidgetTester tester, String label, Offset by) async {
  final drag = await tester.startGesture(tester.getCenter(_tab(label)));
  for (var i = 0; i < 10; i++) {
    await drag.moveBy(by / 10);
    await tester.pump(const Duration(milliseconds: 16));
  }
  await drag.up();
  await tester.pumpAndSettle();
}

const _down = Offset(0, 100);

void main() {
  testWidgets('a tab thrown under the bar is hidden and can come back', (
    tester,
  ) async {
    await _open(tester);
    await _drag(tester, 'Habits', _down);
    expect(_bar(tester), ['home', 'study', 'groups', 'campus']);
    expect(find.byType(TabBoard), findsOneWidget);

    await _drag(tester, 'Habits', const Offset(-150, -100));
    expect(_bar(tester), ['habits', 'home', 'study', 'groups', 'campus']);
  });

  testWidgets('a tab is moved along the bar', (tester) async {
    await _open(tester);
    await _drag(tester, 'Study', const Offset(-160, 0));
    expect(_bar(tester).first, 'study');
    await _drag(tester, 'Study', const Offset(320, 0));
    expect(_bar(tester).last, 'study');
  });

  testWidgets('the last three go back to their place', (tester) async {
    await _open(tester);
    await _drag(tester, 'Habits', _down);
    await _drag(tester, 'Campus', _down);
    final before = tester.getCenter(_tab('Groups'));
    await _drag(tester, 'Groups', _down);
    expect(_bar(tester), ['home', 'study', 'groups']);
    expect(tester.getCenter(_tab('Groups')), before);
  });

  testWidgets('it can be done without a drag', (tester) async {
    await _open(tester);
    Future<void> say(String label, String action) async {
      final semantics = tester.widget<Semantics>(
        find.ancestor(of: _tab(label), matching: find.byType(Semantics)).first,
      );
      semantics.properties.customSemanticsActions![CustomSemanticsAction(
        label: action,
      )]!();
      await tester.pumpAndSettle();
    }

    await say('Study', 'Move earlier');
    await say('Home', 'Hide');
    expect(_bar(tester), ['study', 'habits', 'groups', 'campus']);
    await say('Home', 'Show');
    expect(_bar(tester).last, 'home');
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
      expect(find.byType(NumerTabSlot), findsNWidgets(5));
      expect(tester.takeException(), isNull);
    });
  }
}
