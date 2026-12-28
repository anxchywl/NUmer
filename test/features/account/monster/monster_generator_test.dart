import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/monster/monster_avatar.dart';
import 'package:numer_app/features/account/monster/monster_generator.dart';
import 'package:numer_app/features/account/monster/monster_index.dart';
import 'package:numer_app/features/account/monster/monster_stage.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../../shared/sheet_focus_harness.dart';

Future<List<int>> _pump(
  WidgetTester tester, {
  int? index,
  int longestStreak = 0,
}) async {
  final made = <int>[];
  int? shown = index;
  await tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(
        seed: Colors.indigo,
        brightness: Brightness.light,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => MonsterGenerator(
            index: shown,
            name: 'Aru',
            longestStreak: longestStreak,
            onChanged: (next) => setState(() => made.add(shown = next)),
          ),
        ),
      ),
    ),
  );
  return made;
}

List<int> _numbers(WidgetTester tester) => [
  for (final view in tester.widgetList<MonsterView>(find.byType(MonsterView)))
    view.number,
];

void main() {
  testWidgets('a long streak gives characters of its own', (tester) async {
    final made = await _pump(
      tester,
      index: monsterOffset + 42,
      longestStreak: 30,
    );
    expect(find.bySemanticsLabel('Comet'), findsOneWidget);
    expect(find.bySemanticsLabel('Galaxy'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Planet'));
    await tester.pump(const Duration(seconds: 1));
    expect(made, [rewardAvatarIndex(1)]);
  });

  testWidgets('a tap replaces the character, the old one leaves', (
    tester,
  ) async {
    final made = await _pump(tester, index: monsterOffset + 42);
    expect(_numbers(tester), [42]);

    for (var i = 1; i <= 12; i++) {
      await tester.tap(find.text('Generate'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(MonsterView), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(_numbers(tester), [made.last - monsterOffset]);
    }
    expect(made.toSet(), hasLength(12));
  });

  testWidgets('the swap stays inside the circle', (tester) async {
    await _pump(tester, index: monsterOffset + 42);
    await tester.tap(find.text('Generate'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final circle = find
        .ancestor(of: find.byType(MonsterView), matching: find.byType(ClipOval))
        .first;
    expect(tester.getSize(circle), tester.getSize(find.byType(MonsterStage)));
    expect(
      find.descendant(of: circle, matching: find.byType(MonsterView)),
      findsNWidgets(2),
    );
  });

  testWidgets('tapping again while they swap keeps the last one', (
    tester,
  ) async {
    final made = await _pump(tester);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Generate'));
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(_numbers(tester), [made.last - monsterOffset]);
  });

  testWidgets('the initials stay until the first tap', (tester) async {
    await _pump(tester);
    expect(find.text('A'), findsOneWidget);
    expect(find.byType(MonsterView), findsNothing);
  });

  testWidgets('without motion the new one is there at once and still', (
    tester,
  ) async {
    stopMotion(tester);
    final made = await _pump(tester, index: monsterOffset + 42);
    await tester.tap(find.text('Generate'));
    await tester.pumpAndSettle();
    expect(_numbers(tester), [made.last - monsterOffset]);
  });

  testWidgets('a small avatar is still', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NumerTheme.build(
          seed: Colors.indigo,
          brightness: Brightness.light,
        ),
        home: const Center(
          child: UniversalAvatar(avatarIndex: monsterOffset + 7, size: 32),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(MonsterView)), const Size(32, 32));
  });
}
