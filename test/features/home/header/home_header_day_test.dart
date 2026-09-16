import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/home/header/home_header.dart';

import '../home_fakes.dart';
import '../home_harness.dart';

void main() {
  testWidgets('the header moves on to the new day', (tester) async {
    phoneSize(tester);
    var now = DateTime(2026, 12, 3, 23, 59);
    final state = FakeState()..streakCount = 12;
    final home = HomeHarness(state: state)
      ..studiedToday = true
      ..clock = () => now;
    await home.pump(tester);
    expect(find.textContaining('3'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Studied today')), findsOneWidget);

    now = DateTime(2026, 12, 4);
    home.studiedToday = false;
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(find.textContaining('4'), findsOneWidget);
    expect(find.textContaining('3'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Studied today')), findsNothing);
    expect(state.dayRefreshes, 1);

    now = DateTime(2026, 12, 6, 9);
    home.studiedToday = true;
    for (final phase in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(phase);
    }
    await tester.pump();
    expect(find.textContaining('6'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Studied today')), findsOneWidget);
  });

  testWidgets('the buttons stay on a screen without a status bar', (
    tester,
  ) async {
    phoneSize(tester, const Size(844, 390));
    final home = HomeHarness();
    await home.pump(tester);
    expect(
      tester.getRect(find.byType(ShellAvatarButton)).top,
      greaterThanOrEqualTo(0),
    );
    home.grid(tester).enterEdit();
    await waitHome(tester);
    expect(home.screen(tester).anchors.plusRect!.top, greaterThanOrEqualTo(0));
  });

  testWidgets('the avatar stands in the middle of the date and the streak', (
    tester,
  ) async {
    phoneSize(tester);
    final home = HomeHarness(state: FakeState()..streakCount = 12);
    await home.pump(tester);
    final header = find.byType(HomeHeader);
    final texts = tester.widgetList<Text>(
      find.descendant(of: header, matching: find.byType(Text)),
    );
    final lines = [
      for (final text in texts) tester.getRect(find.byWidget(text)),
    ];
    final top = lines.map((line) => line.top).reduce(math.min);
    final bottom = lines.map((line) => line.bottom).reduce(math.max);
    final avatar = tester.getRect(find.byType(ShellAvatarButton)).center.dy;
    expect(avatar, closeTo((top + bottom) / 2, 3));
  });

  testWidgets('the header leaves with the page and is held while editing', (
    tester,
  ) async {
    phoneSize(tester, const Size(390, 600));
    final home = HomeHarness(state: FakeState()..streakCount = 12);
    await home.pump(tester);
    final avatar = find.byType(ShellAvatarButton);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await waitHome(tester);
    expect(avatar.hitTestable(), findsNothing);

    home.grid(tester).enterEdit();
    await waitHome(tester);
    expect(find.text('Done').hitTestable(), findsOneWidget);

    home.grid(tester).leaveEdit();
    await waitHome(tester);
    expect(find.text('Done').hitTestable(), findsNothing);
  });

  testWidgets('screen readers lose the edit button while home is edited', (
    tester,
  ) async {
    phoneSize(tester);
    final home = HomeHarness();
    await home.pump(tester);
    expect(find.semantics.byLabel('Edit Home'), findsOneWidget);
    home.grid(tester).enterEdit();
    await waitHome(tester);
    expect(find.semantics.byLabel('Edit Home'), findsNothing);
  });
}
