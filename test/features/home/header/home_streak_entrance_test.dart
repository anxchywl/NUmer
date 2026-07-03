import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/header/home_streak_entrance.dart';
import 'package:numer_app/shared/launch/entrance.dart';

import '../home_fakes.dart';
import '../home_harness.dart';

void main() {
  test('the count and the dots end full', () {
    expect(HomeStreakShown.all.count(12), 12);
    expect(HomeStreakShown.all.dot(0), 1);
    expect(const HomeStreakShown(0.2).count(12), 0);
    final middle = const HomeStreakShown(0.5).count(12);
    expect(middle, inExclusiveRange(0, 12));
    // the oldest day leads
    const early = HomeStreakShown(0.5);
    expect(early.dot(6), greaterThan(early.dot(5)));
    expect(early.dot(0), 0);
  });

  for (final (name, firstRun, reduced, counts) in [
    ('counts up after the first run', true, false, true),
    ('is there at once on a usual launch', false, false, false),
    ('is there at once with reduce motion', true, true, false),
  ]) {
    testWidgets('the streak $name', (tester) async {
      Entrance at(EntrancePhase phase) =>
          Entrance(phase, firstRun: firstRun, reduced: reduced);
      final entrance = EntranceController(at(EntrancePhase.waiting));
      addTearDown(entrance.dispose);
      final home = HomeHarness(state: FakeState()..streakCount = 12)
        ..studiedDays = 0x7f;
      await home.pump(
        tester,
        // the first run also plans the tour, which is not of interest here
        stored: const {'home_tour_done_v1_u1': true},
        wrap: (home) => EntranceScope(controller: entrance, child: home),
      );
      expect(find.text('12'), counts ? findsNothing : findsOneWidget);

      entrance.value = at(EntrancePhase.playing);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('12'), counts ? findsNothing : findsOneWidget);
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('12'), findsOneWidget);

      entrance.value = at(EntrancePhase.done);
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
    });
  }

  testWidgets('tiles come in one after another and only once', (tester) async {
    final entrance = EntranceController(const Entrance(EntrancePhase.waiting));
    addTearDown(entrance.dispose);
    final home = HomeHarness();
    await home.pump(
      tester,
      wrap: (home) => EntranceScope(controller: entrance, child: home),
    );
    double shown(String text) => tester
        .widgetList<FadeTransition>(
          find.ancestor(
            of: find.text(text, skipOffstage: false),
            matching: find.byType(FadeTransition, skipOffstage: false),
          ),
        )
        .map((fade) => fade.opacity.value)
        .reduce((a, b) => a * b);
    expect(shown('today small'), 0);
    expect(shown('Edit Home'), 0);
    // the lines of the picture end on the four tiles
    expect(entrance.outlines(), hasLength(4));
    expect(
      entrance.outlines().first.outerRect,
      rectMoreOrLessEquals(home.tile(tester, 1), epsilon: 0.01),
    );

    entrance.value = const Entrance(EntrancePhase.playing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown('today small'), greaterThan(shown('upcoming medium')));
    await tester.pumpAndSettle();
    entrance.value = const Entrance(EntrancePhase.done);
    await tester.pump();
    expect(shown('week medium'), 1);

    await tester.drag(find.text('upcoming medium'), const Offset(0, -300));
    await tester.pump();
    expect(shown('today small'), 1);
  });
}
