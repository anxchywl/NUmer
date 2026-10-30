import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/data/study_days.dart';
import 'package:numer_app/features/habits/models/habit.dart';

import 'session_storage.dart';
import 'zone.dart';

// central europe moves the clock on 2026-03-29 and 2026-10-25
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('local days across a clock change', () {
    useSessionStorage();

    test('each day of a spring week keeps its own bucket', () async {
      await study(DateTime(2026, 3, 29, 23, 15));
      await study(DateTime(2026, 3, 30, 0, 15));

      final series = await Storage.dailySeries(DateTime(2026, 3, 28), 3);

      expect(series, [
        <String, int>{},
        {'math': 1800},
        {'math': 1800},
      ]);
    });

    test(
      'daily totals end at local midnight after the autumn change',
      () async {
        await study(DateTime(2026, 10, 25, 0, 15));
        await study(DateTime(2026, 10, 25, 23, 15));
        await study(DateTime(2026, 10, 26, 0, 15));

        final totals = await Storage.getDailyTotals(
          DateTime(2026, 10, 25),
          DateTime(2026, 10, 25),
        );

        expect(totals, {DateTime(2026, 10, 25): 60});
      },
    );

    test('time over midnight is cut there on both clock changes', () {
      for (final midnight in [DateTime(2026, 3, 30), DateTime(2026, 10, 26)]) {
        final start = midnight.subtract(const Duration(hours: 1));
        final end = midnight.add(const Duration(hours: 1));
        final cut = [
          (start: start, end: midnight),
          (start: midnight, end: end),
        ];

        expect(splitByDay(start, end), cut);
        // a server time is cut at the local midnight as well
        expect(splitByDay(start.toUtc(), end), cut);
      }
    });

    test('a study streak runs through both clock changes', () {
      for (final today in [DateTime(2026, 3, 30), DateTime(2026, 10, 26)]) {
        final days = {
          for (var back = 0; back < 4; back++)
            DateTime(today.year, today.month, today.day - back),
        };

        expect(studyStreak(days, today), 4);
      }
    });

    test('a weekly habit counts the last day of the autumn week', () {
      final habit = Habit(
        id: 'h',
        name: 'Read',
        color: Colors.blue,
        iconCodePoint: 0,
        category: 'Health',
        type: HabitType.yesNo,
        comparator: HabitComparator.atLeast,
        targetValue: 1,
        frequencyType: HabitFrequencyType.repeatsInPeriod,
        frequencyPeriod: HabitPeriod.week,
        frequencyGoal: 1,
        startDate: DateTime(2026, 1, 1),
        createdAt: DateTime(2026, 1, 1),
      );

      expect(
        habit.isGoalMetForPeriod(
          {'2026-10-31': 1},
          DateTime(2026, 10, 28),
          mondayFirst: false,
        ),
        isTrue,
      );
    });
  }, skip: skipUnlessOffsets(1, 2));
}
