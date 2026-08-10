import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/stats/data/habit_stats_loader.dart';

import '../habits/habit_storage.dart';

void main() {
  final uid = useHabitStorage();

  test('a day over a limit is missed', () async {
    final service = LocalHabits();
    final coffee = await service.createHabit(
      uid(),
      draft(
        'Coffee',
        type: HabitType.numeric,
        target: 2,
        comparator: HabitComparator.exactly,
        start: day(1),
      ),
    );
    for (final (ago, amount) in [(1, 3.0), (0, 2.0)]) {
      await service.toggleCompletion(
        userId: uid(),
        habit: coffee!,
        date: day(ago),
        completed: true,
        value: amount,
      );
    }

    final stats = await computeHabitStats(coffee!);

    expect(stats.completed, 1);
    expect(stats.notCompleted, 1);
  });

  test('weeks follow the week start setting', () async {
    final service = LocalHabits();
    final sunday = DateTime.now().weekday % 7 + 7;
    final swim = await service.createHabit(
      uid(),
      draft(
        'Swim',
        frequency: HabitFrequencyType.repeatsInPeriod,
        period: HabitPeriod.week,
        goal: 2,
        start: day(sunday),
        end: day(sunday - 6),
      ),
    );
    for (final ago in [sunday, sunday - 1]) {
      await service.toggleCompletion(
        userId: uid(),
        habit: swim!,
        date: day(ago),
        completed: true,
      );
    }

    final stats = await computeHabitStats(swim!, mondayFirst: false);

    expect((stats.required, stats.completed), (2, 2));
  });
}
