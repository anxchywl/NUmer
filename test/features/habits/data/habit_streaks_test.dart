import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/habits/data/habit_streaks.dart';
import 'package:numer_app/features/habits/habits.dart';

import '../habit_storage.dart';

void main() {
  // a Monday
  final today = DateTime(2026, 11, 30);

  HabitStreaks of(Habit habit, List<DateTime> days, {bool monday = true}) =>
      habitStreaks(
        habit,
        {for (final day in days) dateKey(day)},
        today,
        mondayFirst: monday,
      );

  test('today does not end a run while it is open', () {
    final habit = draft('Read', start: DateTime(2026, 11));
    final days = [for (var d = 25; d <= 29; d++) DateTime(2026, 11, d)];
    expect(of(habit, days), (current: 5, longest: 5));
    expect(of(habit, [...days, today]), (current: 6, longest: 6));
    expect(of(habit, days.sublist(0, 4)), (current: 0, longest: 4));
  });

  test('rest days do not end a run', () {
    final habit = draft(
      'Gym',
      frequency: HabitFrequencyType.specificDays,
      days: {1, 3, 5},
      start: DateTime(2026, 11, 2),
    );
    expect(of(habit, [DateTime(2026, 11, 25), DateTime(2026, 11, 27), today]), (
      current: 3,
      longest: 3,
    ));
  });

  test('a habit that is due on no day has no streak', () {
    final habit = draft('Never', frequency: HabitFrequencyType.specificDays);
    expect(of(habit, const []), (current: 0, longest: 0));
  });

  test('weeks count from the first day of the week the user chose', () {
    final habit = draft(
      'Swim',
      frequency: HabitFrequencyType.repeatsInPeriod,
      period: HabitPeriod.week,
      goal: 2,
      start: DateTime(2026, 11, 9),
    );
    // saturday and sunday are one week only when it starts on monday
    final days = [DateTime(2026, 11, 28), DateTime(2026, 11, 29)];
    expect(of(habit, days).current, 1);
    expect(of(habit, days, monday: false).current, 0);
  });

  test('a month shorter than the goal is met by every day of it', () {
    List<DateTime> month(int month, {int but = 0}) => [
      for (var d = 1; d <= DateTime(2026, month + 1, 0).day - but; d++)
        DateTime(2026, month, d),
    ];
    for (final goal in [30, 31]) {
      final habit = draft(
        'Read',
        frequency: HabitFrequencyType.repeatsInPeriod,
        period: HabitPeriod.month,
        goal: goal,
        start: DateTime(2026),
      );
      final winter = [...month(1), ...month(2), ...month(3)];
      expect(of(habit, winter).longest, 3, reason: '$goal days');
      final gap = [...month(1), ...month(2, but: 1), ...month(3)];
      expect(of(habit, gap).longest, 1, reason: '$goal days');

      // the same after an edit, which judges each month by its own rule
      final edited = habit.copyWith(
        previousRules: [habit.rule.copyWith(until: DateTime(2026, 5))],
      );
      expect(of(edited, winter).longest, 3, reason: '$goal days, edited');

      Map<String, double> done(List<DateTime> days) => {
        for (final day in days) dateKey(day): 1,
      };
      final last = DateTime(2026, 2, 28);
      expect(habit.isGoalMetForPeriod(done(month(2)), last), isTrue);
      expect(habit.isGoalMetForPeriod(done(month(2, but: 1)), last), isFalse);
    }
  });

  group('a limit', () {
    Habit coffee({
      Map<int, double> cups = const {},
      HabitFrequencyType frequency = HabitFrequencyType.daily,
      Set<int> days = const {},
      int? goal,
    }) =>
        draft(
          'Coffee',
          type: HabitType.numeric,
          target: 3,
          comparator: HabitComparator.lessThan,
          frequency: frequency,
          days: days,
          goal: goal,
          period: goal == null ? null : HabitPeriod.week,
          start: DateTime(2026, 11, 25),
        ).copyWith(
          last7: {
            for (final MapEntry(:key, :value) in cups.entries)
              dateKey(DateTime(2026, 11, key)): value,
          },
        );
    HabitStreaks kept(Habit habit) =>
        habitStreaks(habit, habitKeptKeys(habit, today), today);
    bool isDone(Habit habit, int day) =>
        habit.isDoneOn(DateTime(2026, 11, day), today: today);

    test('is kept by a day with nothing, from its start to yesterday', () {
      final habit = coffee(cups: {27: 3, 28: 4});
      expect(isDone(habit, 24), isFalse);
      expect(isDone(habit, 25), isTrue);
      expect(isDone(habit, 27), isTrue);
      expect(isDone(habit, 28), isFalse);
      expect(isDone(habit, 29), isTrue);
      expect(isDone(habit, 30), isFalse);
    });

    test('counts an open today for the run until it is passed', () {
      expect(kept(coffee()), (current: 6, longest: 6));
      expect(kept(coffee(cups: {28: 4})), (current: 2, longest: 3));
      expect(kept(coffee(cups: {30: 2})), (current: 6, longest: 6));
      expect(kept(coffee(cups: {30: 4})), (current: 0, longest: 5));
    });

    test('is neutral on a day that is not due', () {
      final habit = coffee(
        frequency: HabitFrequencyType.specificDays,
        days: {1, 3, 5},
      );
      expect(isDone(habit, 26), isFalse);
      expect(kept(habit), (current: 3, longest: 3));
    });

    test('stays on every day of a week whose goal is met', () {
      final habit = coffee(
        frequency: HabitFrequencyType.repeatsInPeriod,
        goal: 2,
        cups: {25: 1, 26: 1},
      );
      final friday = DateTime(2026, 11, 27);
      expect(isHabitDueOn(habit, friday, WeekStart.monday), isTrue);
    });
  });

  test('an empty day keeps no other habit', () {
    final habit = draft('Read', start: DateTime(2026, 11, 25));
    expect(habitKeptKeys(habit, today), isEmpty);
  });

  group('a weekly goal that ended', () {
    HabitStreaks ended(DateTime end, List<int> days) => of(
      draft(
        'Swim',
        frequency: HabitFrequencyType.repeatsInPeriod,
        period: HabitPeriod.week,
        goal: 1,
        start: DateTime(2026, 11, 2),
        end: end,
      ),
      [for (final day in days) DateTime(2026, 11, day)],
    );

    test('keeps its run', () {
      expect(ended(DateTime(2026, 11, 15), [3, 10]).current, 2);
    });

    test('does not judge a week it left halfway', () {
      expect(ended(DateTime(2026, 11, 17), [3, 10]).current, 2);
    });

    test('loses it in a missed last week', () {
      expect(ended(DateTime(2026, 11, 15), [3]).current, 0);
    });
  });
}
