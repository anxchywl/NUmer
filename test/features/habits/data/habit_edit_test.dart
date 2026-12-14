import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/habits/habits.dart';

import '../habit_storage.dart';

void main() {
  final uid = useHabitStorage();
  late LocalHabits service;

  setUp(() => service = LocalHabits());

  Future<Habit> current() async => (await service.getHabits(uid())).single;

  // the values of the days before today, the first one is of today
  Future<Habit> make(Habit habit, [List<double> values = const []]) async {
    final made = (await service.createHabit(uid(), habit))!;
    for (final (ago, value) in values.indexed) {
      if (value <= 0) continue;
      await service.toggleCompletion(
        userId: uid(),
        habit: made,
        date: day(ago),
        completed: true,
        value: value,
      );
    }
    return current();
  }

  Future<Habit> edit(Habit before, Habit after) async =>
      (await service.editHabit(uid(), before: before, after: after))!;

  Future<void> study(String course, int ago, Duration length) {
    final noon = day(ago).startOfDay.add(const Duration(hours: 8));
    return Storage.addSession(
      courseId: course,
      startLocal: noon,
      endLocal: noon.add(length),
    );
  }

  Habit water([double target = 8]) =>
      draft('Water', type: HabitType.numeric, target: target);

  test('a higher goal leaves the days before done', () async {
    final habit = await make(water(), [8, 8, 9, 8]);
    expect(habit.currentStreak, 4);

    final next = await edit(habit, habit.copyWith(targetValue: 10));

    expect(next.isDoneOn(day(0)), isFalse);
    expect(next.asOf(day(0)).targetValue, 10);
    for (final ago in [1, 2, 3]) {
      expect(next.isDoneOn(day(ago)), isTrue);
      expect(next.asOf(day(ago)).targetValue, 8);
    }
    expect(next.last7, habit.last7);
    expect(next.currentStreak, 3);
    expect(next.totalCompletions, 3);
  });

  test('a lower goal does not finish a missed day', () async {
    final habit = await make(water(), [3, 3, 8]);
    final next = await edit(habit, habit.copyWith(targetValue: 3));
    expect(next.isDoneOn(day(0)), isTrue);
    expect(next.isDoneOn(day(1)), isFalse);
  });

  group('another type', () {
    test('counts from tomorrow once today is logged', () async {
      final habit = await make(draft('Read'), [1, 1, 1]);

      final next = await edit(
        habit,
        habit.copyWith(type: HabitType.numeric, targetValue: 20, unit: 'pages'),
      );

      expect(next.type, HabitType.numeric);
      expect(next.asOf(day(0)).type, HabitType.yesNo);
      expect(next.asOf(day(-1)).type, HabitType.numeric);
      expect(next.isDoneOn(day(0)), isTrue);
      expect(next.currentStreak, 3);
      expect(next.totalCompletions, 3);
    });

    test('counts from today while nothing is logged', () async {
      final habit = await make(water(), [0, 3, 8]);

      final next = await edit(
        habit,
        habit.copyWith(type: HabitType.yesNo, targetValue: 1),
      );

      expect(next.asOf(day(0)).type, HabitType.yesNo);
      // three of eight glasses is still not a done day
      expect(next.isDoneOn(day(1)), isFalse);
      expect(next.isDoneOn(day(2)), isTrue);
      expect(next.amountOn(day(1)), 3);
    });

    test('changed back is as if nothing happened', () async {
      final habit = await make(draft('Read'), [1, 1]);
      final other = await edit(
        habit,
        habit.copyWith(type: HabitType.time, targetValue: 600),
      );
      final back = await edit(
        other,
        other.copyWith(type: HabitType.yesNo, targetValue: 1),
      );
      expect(back.previousRules, isEmpty);
      expect(back.currentStreak, 2);
    });

    test('logs an earlier day the way that day was', () async {
      final habit = await make(draft('Read'), [0, 1]);
      final next = await edit(
        habit,
        habit.copyWith(type: HabitType.time, targetValue: 600),
      );
      await service.toggleCompletion(
        userId: uid(),
        habit: next,
        date: day(2),
        completed: true,
      );
      expect((await current()).isDoneOn(day(2)), isTrue);
      expect((await current()).totalCompletions, 2);
    });
  });

  test('several edits keep each their own days', () async {
    var habit = await make(water(), [0, 8, 8]);
    final db = LocalDatabase.instance;
    habit = await edit(habit, habit.copyWith(targetValue: 5));
    // stands in for an edit that was made two days ago
    final local = db.getHabitById(habit.id)!;
    local.rulesJson = local.rulesJson.replaceAll(
      dateKey(day(0)),
      dateKey(day(2)),
    );
    await db.putHabit(local);

    habit = await edit(await current(), habit.copyWith(targetValue: 12));

    expect(habit.asOf(day(3)).targetValue, 8);
    expect(habit.asOf(day(2)).targetValue, 5);
    expect(habit.asOf(day(1)).targetValue, 5);
    expect(habit.asOf(day(0)).targetValue, 12);
  });

  test('another word for the unit reaches the days before', () async {
    final habit = await make(water().copyWith(unit: 'glases'), [8, 8]);
    final next = await edit(habit, habit.copyWith(unit: 'glasses'));
    expect(next.previousRules, isEmpty);
    expect(next.asOf(day(1)).unit, 'glasses');
  });

  test('another unit with another goal is a new count', () async {
    final habit = await make(water().copyWith(unit: 'glasses'), [8, 8]);
    final next = await edit(
      habit,
      habit.copyWith(unit: 'ml', targetValue: 2000),
    );
    expect(next.isDoneOn(day(0)), isTrue);
    expect(next.asOf(day(1)).unit, 'glasses');
    expect(next.asOf(day(-1)).unit, 'ml');
  });

  group('another frequency', () {
    test('keeps today and the days before', () async {
      final habit = await make(draft('Read'), [1, 1, 1]);
      final next = await edit(
        habit,
        habit.copyWith(
          frequencyType: HabitFrequencyType.specificDays,
          weekDays: {day(-2).weekday},
        ),
      );
      expect(next.isScheduledFor(day(0)), isTrue);
      expect(next.isScheduledFor(day(-1)), isFalse);
      expect(next.isScheduledFor(day(-2)), isTrue);
      expect(next.currentStreak, 3);
    });

    test('turns days into weeks and keeps the run', () async {
      final habit = await make(draft('Read', start: day(28)), [
        0,
        for (var i = 0; i < 28; i++) 1,
      ]);
      expect(habit.currentStreak, 28);
      final next = await edit(
        habit,
        habit.copyWith(
          frequencyType: HabitFrequencyType.repeatsInPeriod,
          frequencyGoal: 3,
          frequencyPeriod: HabitPeriod.week,
        ),
      );
      expect(next.currentStreak, greaterThanOrEqualTo(4));
    });

    test('turns weeks into days and keeps the run', () async {
      final now = DateTime.now().weekday;
      final habit = await make(
        draft(
          'Swim',
          frequency: HabitFrequencyType.repeatsInPeriod,
          goal: 2,
          period: HabitPeriod.week,
          start: day(now + 13),
        ),
        [
          for (var ago = 0; ago < now + 14; ago++)
            const {1, 2}.contains(day(ago).weekday) && ago > 0 ? 1 : 0,
        ],
      );
      final next = await edit(
        habit,
        habit.copyWith(
          frequencyType: HabitFrequencyType.daily,
          frequencyGoal: null,
        ),
      );
      expect(next.currentStreak, greaterThanOrEqualTo(4));
    });

    test('a cycle of the past keeps its days', () async {
      final habit = await make(
        draft(
          'Gym',
          frequency: HabitFrequencyType.interval,
          work: 2,
          goal: 1,
          start: day(6),
        ),
        [0, 0, 1, 1],
      );
      final asked = [
        for (var ago = 1; ago < 7; ago++) habit.isScheduledFor(day(ago)),
      ];
      final next = await edit(habit, habit.copyWith(startDate: day(8)));
      expect([
        for (var ago = 1; ago < 7; ago++) next.isScheduledFor(day(ago)),
      ], asked);
    });
  });

  group('dates', () {
    test('never leave a logged day outside', () async {
      final habit = await make(draft('Read'), [0, 1, 0, 0, 1]);
      final next = await edit(
        habit,
        habit.copyWith(startDate: day(0), endDate: day(3)),
      );
      expect(next.isScheduledFor(day(4)), isTrue);
      expect(next.isScheduledFor(day(1)), isTrue);
      expect(dateKey(next.startDate), dateKey(day(4)));
      expect(dateKey(next.endDate!), dateKey(day(1)));
    });

    test('an end can be taken away', () async {
      final habit = await make(draft('Read', end: day(-5)), [1]);
      final next = await edit(habit, habit.copyWith(endDate: null));
      expect(next.endDate, isNull);
      expect((await current()).isScheduledFor(day(-30)), isTrue);
    });

    test('a habit begun again does not miss the time it was over', () async {
      final habit = await make(draft('Read', end: day(4)), [
        0,
        0,
        0,
        0,
        1,
        1,
        1,
      ]);
      expect(habit.currentStreak, 3);
      final next = await edit(habit, habit.copyWith(endDate: null));
      expect(next.currentStreak, 3);
      expect(next.isScheduledFor(day(2)), isFalse);
      expect(next.isScheduledFor(day(5)), isTrue);
      expect(next.isScheduledFor(day(0)), isTrue);
    });
  });

  test('what another device changed meanwhile is kept', () async {
    final shown = await make(water());
    await edit(
      shown,
      shown.copyWith(targetValue: 6, color: Colors.red, category: 'Home'),
    );
    final next = await edit(shown, shown.copyWith(name: 'Tea'));
    expect(next.name, 'Tea');
    expect(next.targetValue, 6);
    expect(next.category, 'Home');
  });

  group('a course connected after studying it', () {
    for (final (type, target, amount) in [
      (HabitType.time, 7200.0, 3600),
      (HabitType.yesNo, 1.0, 1),
    ]) {
      test('counts today for a new ${type.name} habit', () async {
        await study('a', 0, const Duration(hours: 1));
        await study('a', 1, const Duration(hours: 1));
        await make(draft('Study', type: type, target: target, courses: ['a']));
        expect((await current()).last7, {dateKey(day(0)): amount});
      });

      test('counts today for a changed ${type.name} habit', () async {
        await study('a', 0, const Duration(hours: 1));
        final habit = await make(draft('Study', type: type, target: target));
        await edit(habit, habit.copyWith(connectedCourseIds: ['a']));
        expect((await current()).last7, {dateKey(day(0)): amount});
      });
    }

    test('adds to what was typed in', () async {
      await study('a', 0, const Duration(hours: 1));
      final habit = await make(
        draft('Study', type: HabitType.time, target: 7200),
        [1800],
      );
      await edit(habit, habit.copyWith(connectedCourseIds: ['a']));
      expect((await current()).amountOn(day(0)), 5400);
    });

    test('leaves a cleared day alone when the name changes', () async {
      final habit = await make(draft('Study', courses: ['a']));
      await study('a', 0, const Duration(hours: 1));
      await edit(habit, habit.copyWith(name: 'Maths'));
      expect((await current()).last7, isEmpty);
    });
  });

  test('time studied in a course that is let go stays', () async {
    await study('a', 1, const Duration(hours: 1));
    final habit = await make(
      draft('Study', type: HabitType.time, target: 3600, courses: ['a']),
      [0, 4200],
    );

    await edit(habit, habit.copyWith(connectedCourseIds: ['b']));
    await study('b', 1, const Duration(minutes: 10));
    await service.syncTimeHabitsForCourse(uid(), 'b', day(1));

    expect((await current()).amountOn(day(1)), 4800);
  });

  test('a page from before an edit logs by the new goal', () async {
    final shown = await make(water());
    await edit(shown, shown.copyWith(targetValue: 4));
    await service.toggleCompletion(
      userId: uid(),
      habit: shown,
      date: day(0),
      completed: true,
      value: 4,
    );
    expect((await current()).totalCompletions, 1);
    expect((await current()).currentStreak, 1);
  });

  test('rules survive a restart and broken ones are skipped', () async {
    final habit = await make(water(), [8, 8]);
    final next = await edit(habit, habit.copyWith(targetValue: 10));
    final id = uid();
    await Storage.closeForSignOut();
    await Storage.configureForUser(id);
    expect((await current()).asOf(day(1)).targetValue, 8);

    final db = LocalDatabase.instance;
    for (final broken in ['{', '{}', '[1, {"until": 5}, {}]']) {
      final local = db.getHabitById(next.id)!..rulesJson = broken;
      await db.putHabit(local);
      expect((await current()).previousRules, isEmpty);
    }
  });
}
