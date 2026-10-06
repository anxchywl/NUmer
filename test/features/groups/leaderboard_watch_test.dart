import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/data/leaderboard_watch.dart';
import 'package:numer_app/features/groups/groups.dart';

import 'groups_harness.dart';

void _resume(WidgetTester tester) {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

void main() {
  testWidgets('it listens again by itself, and on resume once it gave up', (
    tester,
  ) async {
    final groups = FakeGroups();
    final today = groups.ranking[StatisticsPeriod.today]!
      ..error = StateError('offline');
    final watch = LeaderboardWatch(
      groups,
      'g1',
      // a run close to midnight would load once more
      now: () => DateTime(2026, 11, 30, 12),
    );
    await tester.pump();
    expect(watch.hasFailed, isTrue);
    expect(groups.watched, hasLength(1));

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(groups.watched, hasLength(2));

    for (final wait in [4, 8, 16, 32, 64, 128]) {
      await tester.pump(Duration(seconds: wait));
      await tester.pump();
    }
    expect(groups.watched, hasLength(6));

    today
      ..error = null
      ..value = [student('me', 5)];
    _resume(tester);
    await tester.pump();
    expect(watch.hasFailed, isFalse);
    expect(watch.members, hasLength(1));
    watch.dispose();
  });

  testWidgets('midnight forgets yesterday and asks again', (tester) async {
    var now = DateTime(2026, 11, 30, 23, 59, 30);
    final groups = FakeGroups();
    groups.ranking[StatisticsPeriod.today]!.value = [student('me', 5)];
    final watch = LeaderboardWatch(groups, 'g1', now: () => now);
    await tester.pump();
    expect(watch.day, DateTime(2026, 11, 30));

    now = DateTime(2026, 12, 1, 0, 0, 1);
    await tester.pump(const Duration(seconds: 31));
    expect(watch.day, DateTime(2026, 12));
    expect(groups.watched, hasLength(2));
    watch.dispose();
  });
}
