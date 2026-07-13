import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/stats/data/habit_stats_loader.dart';
import 'package:numer_app/features/stats/data/stats_loader.dart';
import 'package:numer_app/features/stats/models/stats_models.dart';
import 'package:numer_app/features/stats/stats_labels.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'session_storage.dart';
import 'zone.dart';

Habit _habit({
  required DateTime start,
  DateTime? end,
  HabitFrequencyType type = HabitFrequencyType.daily,
  HabitPeriod? period,
  int? goal,
  int interval = 0,
}) => Habit(
  id: 'h',
  name: 'Read',
  color: Colors.blue,
  iconCodePoint: 0,
  category: 'Health',
  type: HabitType.yesNo,
  targetValue: 1,
  comparator: HabitComparator.atLeast,
  frequencyType: type,
  frequencyPeriod: period,
  frequencyGoal: goal,
  intervalDays: interval,
  startDate: start,
  endDate: end,
  createdAt: start,
);

Future<void> _complete(Iterable<String> dateKeys) async {
  for (final key in dateKeys) {
    await Storage.putHabitHistory(
      LocalHabitHistory(
        id: 'h_$key',
        uid: 'u1',
        habitId: 'h',
        dateKey: key,
        completedAtMs: 1,
        updatedAtMs: 1,
        value: 1,
      ),
    );
  }
}

Future<StatsPeriod> _week(DateTime now, {int shift = 0, WeekStart? start}) =>
    loadStats(
      range: Range.week,
      shift: shift,
      weekStart: start ?? WeekStart.monday,
      courseIds: const {'math'},
      now: now,
    );

// central europe moves the clock on 2026-03-29 and 2026-10-25
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('statistics across a clock change', () {
    useSessionStorage();

    test('the weeks around both changes start and end at midnight', () {
      final spring = rangeBounds(
        DateTime(2026, 4, 1),
        Range.week,
        -1,
        WeekStart.monday,
      );
      final autumn = rangeBounds(
        DateTime(2026, 10, 25, 12),
        Range.week,
        0,
        WeekStart.monday,
      );

      expect(spring, (DateTime(2026, 3, 23), DateTime(2026, 3, 30)));
      expect(autumn, (DateTime(2026, 10, 19), DateTime(2026, 10, 26)));
    });

    test('a spring week keeps its seventh bar', () async {
      await study(DateTime(2026, 3, 29, 12));

      final week = await _week(DateTime(2026, 3, 29, 23));

      expect(week.bars.map((bar) => bar.date), [
        for (var day = 23; day <= 29; day++) DateTime(2026, 3, day),
      ]);
      expect(week.bars.last.seconds, 1800);
      expect(week.averageDay, 1800 ~/ 7);
    });

    test('the bars of an autumn week start at midnight', () async {
      await study(DateTime(2026, 10, 25, 23, 15));

      final week = await _week(
        DateTime(2026, 10, 28, 12),
        start: WeekStart.sunday,
      );

      expect(week.bars.map((bar) => bar.date), [
        DateTime(2026, 10, 25),
        for (var day = 26; day <= 31; day++) DateTime(2026, 10, day),
      ]);
      expect(week.bars.first.seconds, 1800);
    });

    test('last week is compared up to the same time on the clock', () async {
      // the sunday before the change, an hour is missing since then
      await study(DateTime(2026, 3, 22, 12));
      await study(DateTime(2026, 3, 22, 12, 30));

      final week = await _week(DateTime(2026, 3, 29, 12, 30));

      expect(week.previous, 1800);
    });

    test('the history puts the last hour of the long day in it', () async {
      await study(DateTime(2026, 10, 25, 23, 15));
      await study(DateTime(2026, 10, 26, 0, 15));

      final all = await loadSessions();
      final day = await loadSessions(
        from: DateTime(2026, 10, 25),
        to: DateTime(2026, 10, 26),
      );

      expect(all.days.map((day) => day.day), [
        DateTime(2026, 10, 26),
        DateTime(2026, 10, 25),
      ]);
      expect(day.list.single.start, DateTime(2026, 10, 25, 23, 15));
    });

    test('the week label ends on the sunday of the change', () async {
      final week = await _week(DateTime(2026, 4, 1), shift: -1);
      final l10n = lookupAppLocalizations(const Locale('en'));
      await initializeDateFormatting('en');

      expect(periodTitle(l10n, week), '23 - 29 Mar');
    });

    test('daily habit statistics count every day of the spring week', () async {
      await _complete([for (var day = 23; day <= 30; day++) '2026-03-$day']);

      final stats = await computeHabitStats(
        _habit(start: DateTime(2026, 3, 23), end: DateTime(2026, 3, 30)),
      );

      expect((stats.required, stats.completed), (8, 8));
    });

    test('weekly habit statistics keep weeks aligned to monday', () async {
      await _complete(['2026-10-25', '2026-10-26']);

      final stats = await computeHabitStats(
        _habit(
          start: DateTime(2026, 10, 19),
          end: DateTime(2026, 11, 1),
          type: HabitFrequencyType.repeatsInPeriod,
          period: HabitPeriod.week,
          goal: 1,
        ),
      );

      expect((stats.required, stats.completed), (2, 2));
    });

    test('an interval habit keeps its rhythm after the spring change', () {
      final habit = _habit(
        start: DateTime(2026, 3, 28),
        type: HabitFrequencyType.interval,
        interval: 1,
        goal: 1,
      );
      final scheduled = [
        for (var day = 28; day <= 33; day++)
          habit.isScheduledFor(DateTime(2026, 3, day)),
      ];

      expect(scheduled, [true, false, true, false, true, false]);
    });

    test('the course week runs from midnight to midnight', () {
      expect(weekBoundsAround(DateTime(2026, 10, 28, 12), WeekStart.sunday), (
        DateTime(2026, 10, 25),
        DateTime(2026, 11, 1),
      ));
      expect(weekBoundsAround(DateTime(2026, 3, 31, 12), WeekStart.sunday), (
        DateTime(2026, 3, 29),
        DateTime(2026, 4, 5),
      ));
    });

    test('the group week starts on monday at midnight', () {
      final autumn = StatisticsPeriod.last7Days.getDateRange(
        DateTime(2026, 10, 25, 12),
      );
      final spring = StatisticsPeriod.last7Days.getDateRange(
        DateTime(2026, 3, 29, 12),
      );

      expect(autumn.$1, DateTime(2026, 10, 19));
      expect(spring.$1, DateTime(2026, 3, 23));
    });
  }, skip: skipUnlessOffsets(1, 2));
}
