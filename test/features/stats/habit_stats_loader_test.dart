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
}
