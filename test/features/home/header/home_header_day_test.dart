import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/home/header/home_streak_days.dart';

import '../home_fakes.dart';
import '../home_harness.dart';

void main() {
  testWidgets('the header moves on to the new day', (tester) async {
    phoneSize(tester);
    var now = DateTime(2026, 12, 3, 23, 59);
    final state = FakeState()..streakCount = 12;
    final home = HomeHarness(state: state)
      ..studiedDays = 1
      ..clock = () => now;
    await home.pump(tester);
    expect(find.textContaining('3'), findsOneWidget);
    expect(find.text('Studied today'), findsOneWidget);

    now = DateTime(2026, 12, 4);
    // yesterday is the last day of study now
    home.studiedDays = 2;
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(find.textContaining('4'), findsOneWidget);
    expect(find.textContaining('3'), findsNothing);
    expect(find.text('Studied today'), findsNothing);
    expect(state.dayRefreshes, 1);

    now = DateTime(2026, 12, 6, 9);
    home.studiedDays = 1;
    for (final phase in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(phase);
    }
    await tester.pump();
    expect(find.textContaining('6'), findsOneWidget);
    expect(find.text('Studied today'), findsOneWidget);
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

  testWidgets('the days fade away under plus and done', (tester) async {
    phoneSize(tester, const Size(800, 900));
    final home = HomeHarness(state: FakeState()..streakCount = 12);
    await home.pump(tester);
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(HomeStreakDays),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(opacity(), 1);
    home.grid(tester).enterEdit();
    await waitHome(tester);
    expect(opacity(), 0);
    home.grid(tester).leaveEdit();
    await waitHome(tester);
    expect(opacity(), 1);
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
