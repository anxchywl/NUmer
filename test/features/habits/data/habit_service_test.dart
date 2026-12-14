import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/habits/habits.dart';

import '../habit_storage.dart';

void main() {
  final uid = useHabitStorage();
  late LocalHabits service;

  setUp(() => service = LocalHabits());

  Future<Habit> add(Habit habit) async =>
      (await service.createHabit(uid(), habit))!;

  Future<Habit> current(String id) async =>
      (await service.getHabits(uid())).firstWhere((habit) => habit.id == id);

  Future<void> log(Habit habit, int ago, double value) =>
      service.toggleCompletion(
        userId: uid(),
        habit: habit,
        date: day(ago),
        completed: value > 0,
        value: value,
      );

  Future<List<String>> names() async => [
    for (final habit in await service.getHabits(uid())) habit.name,
  ];

  // what an older version did
  Future<void> archive(String id) =>
      Storage.putHabit(Storage.getHabitById(id)!..archived = true);

  // stands in for a push, which leaves the records clean
  Future<void> pushed() async {
    final db = LocalDatabase.instance;
    for (final habit in db.habits(includeDeleted: true).toList()) {
      habit
        ..dirty = false
        ..resetPending = false;
      await db.putHabit(habit);
    }
    for (final entry in db.habitHistory(includeDeleted: true).toList()) {
      entry.dirty = false;
      await db.putHabitHistory(entry);
    }
  }

  test('an edit keeps the place, the state and the history', () async {
    await add(draft('First'));
    final habit = await add(draft('Second'));
    // the sheet still holds the habit as it was before these days
    await log(habit, 0, 1);
    await log(habit, 1, 1);

    await service.editHabit(
      uid(),
      before: habit,
      after: habit.copyWith(name: 'Renamed'),
    );

    final edited = await current(habit.id);
    expect(edited.name, 'Renamed');
    expect(edited.sortOrder, 1);
    expect(edited.totalCompletions, 2);
    expect(edited.currentStreak, 2);
    expect(edited.last7, hasLength(2));
  });

  test('an edit does not bring back a habit removed meanwhile', () async {
    final habit = await add(draft('Read'));
    await service.deleteHabit(uid(), habit.id);

    final saved = await service.editHabit(
      uid(),
      before: habit,
      after: habit.copyWith(name: 'Back'),
    );

    expect(saved, isNull);
    expect(await names(), isEmpty);
  });

  test('the hundred and first habit is refused', () async {
    for (var i = 0; i < maxHabits; i++) {
      await add(draft('$i'));
    }
    await expectLater(add(draft('more')), throwsA(isA<HabitLimitReached>()));
    // the lock is free again
    expect(await names(), hasLength(maxHabits));
    await archive('h0');
    await add(draft('more'));
  });

  test(
    'a habit archived by an older version returns with its history',
    () async {
      final habit = await add(draft('Read'));
      await log(habit, 0, 1);

      await archive(habit.id);
      expect(await names(), isEmpty);
      final archived = await service.archivedHabitsStream(uid()).first;
      expect(archived.single.last7, hasLength(1));

      await service.unarchiveHabit(uid(), habit.id);
      expect((await current(habit.id)).currentStreak, 1);
    },
  );

  test('a deleted habit takes its days along, also on the server', () async {
    final habit = await add(draft('Read'));
    await log(habit, 0, 1);
    await pushed();

    expect(await service.deleteHabit(uid(), habit.id), isTrue);

    expect(await names(), isEmpty);
    final db = LocalDatabase.instance;
    expect(db.dirtyHabits().single.deleted, isTrue);
    expect(db.dirtyHabitHistory().single.deleted, isTrue);
    expect(await service.deleteHabit(uid(), 'gone'), isFalse);
  });

  test('the order holds habits a sync brought during the drag', () async {
    for (final name in ['a', 'b', 'c']) {
      await add(draft(name));
    }
    await service.setHabitOrder(uid(), ['h2', 'gone', 'h0']);
    expect(await names(), ['c', 'a', 'b']);
  });

  test('only habits that moved are sent again', () async {
    for (final name in ['a', 'b', 'c']) {
      await add(draft(name));
    }
    await pushed();
    await service.setHabitOrder(uid(), ['h0', 'h2', 'h1']);
    expect(
      LocalDatabase.instance.dirtyHabits().map((habit) => habit.id).toSet(),
      {'h1', 'h2'},
    );
  });

  test('several logs of one day count as one completion', () async {
    final habit = await add(draft('Water', type: HabitType.numeric, target: 8));
    await log(habit, 0, 3);
    expect((await current(habit.id)).totalCompletions, 0);
    await log(habit, 0, 8);
    await log(habit, 0, 9);
    expect((await current(habit.id)).totalCompletions, 1);
    await log(habit, 0, 0);
    expect((await current(habit.id)).totalCompletions, 0);
  });

  test('quick taps end in the state of the last one', () async {
    final habit = await add(draft('Read'));
    await Future.wait([
      for (var i = 0; i < 7; i++)
        service.toggleCompletion(
          userId: uid(),
          habit: habit,
          date: day(0),
          completed: i.isEven,
        ),
    ]);
    final after = await current(habit.id);
    expect(after.isDoneOn(day(0)), isTrue);
    expect(after.totalCompletions, 1);
  });

  test('a day before the start is not logged', () async {
    final habit = await add(draft('Read', start: day(2)));
    await log(habit, 3, 1);
    expect((await current(habit.id)).last7, isEmpty);
  });

  test(
    'a save under way at sign-out does not reach the next account',
    () async {
      final first = uid();
      final habit = await add(draft('Read'));
      await Storage.closeForSignOut();
      await Storage.configureForUser('$first-next');

      await service.toggleCompletion(
        userId: first,
        habit: habit,
        date: day(0),
        completed: true,
      );
      await service.createHabit(first, draft('Late'));
      await service.deleteHabit(first, habit.id);
      await service.setHabitOrder(first, [habit.id]);

      expect(LocalDatabase.instance.habits(includeDeleted: true), isEmpty);
      expect(
        LocalDatabase.instance.habitHistory(includeDeleted: true),
        isEmpty,
      );
    },
  );

  test('a sign-out in the middle of the save is quiet', () async {
    final habit = await add(draft('Read'));
    final saves = [
      for (var i = 0; i < 5; i++) log(habit, i, 1),
      service.deleteHabit(uid(), habit.id),
    ];
    final closing = Storage.closeForSignOut();
    await Future.wait([...saves, closing]);
  });

  test('a habit connected to a course that is gone still logs', () async {
    final habit = await add(
      draft('Study', type: HabitType.time, target: 600, courses: ['gone']),
    );
    await log(habit, 0, 600);
    await service.syncTimeHabitsForCourse(uid(), 'gone', day(0));
    expect((await current(habit.id)).amountOn(day(0)), 600);
  });

  test('a listener is told about each change', () async {
    final seen = <int>[];
    final watch = service
        .habitsStream(uid())
        .listen((habits) => seen.add(habits.length));
    await add(draft('Read'));
    await service.deleteHabit(uid(), 'h0');
    await pumpEventQueue();
    expect(seen.first, 0);
    expect(seen, contains(1));
    expect(seen.last, 0);
    unawaited(watch.cancel());
  });

  group('a removed session', () {
    Future<Habit> studied() async {
      final habit = await add(draft('Study', courses: ['c']));
      await service.updateHabitProgressFromCourse(
        userId: uid(),
        courseId: 'c',
        date: day(0),
        deltaSeconds: 600,
      );
      return habit;
    }

    Future<void> remove() =>
        service.checkAndRevertHabitCompletion(uid(), 'c', day(0));

    test('takes back the mark it made', () async {
      final habit = await studied();
      expect((await current(habit.id)).amountOn(day(0)), 1);
      await remove();
      expect((await current(habit.id)).amountOn(day(0)), 0);
    });

    test('leaves a mark made by hand', () async {
      final habit = await add(draft('Study', courses: ['c']));
      await log(habit, 0, 1);
      await remove();
      expect((await current(habit.id)).amountOn(day(0)), 1);
    });

    test(
      'takes back a mark whose maker an older version did not keep',
      () async {
        final habit = await studied();
        final db = LocalDatabase.instance;
        final entry = db.habitHistory().single..manualValue = null;
        await db.putHabitHistory(entry);
        await remove();
        expect((await current(habit.id)).amountOn(day(0)), 0);
      },
    );
  });

  test('studied time stays when less is set', () async {
    final habit = await add(
      draft('Study', type: HabitType.time, target: 7200, courses: ['c']),
    );
    final now = DateTime.now();
    final noon = DateTime(now.year, now.month, now.day, 12);
    await Storage.addSession(
      courseId: 'c',
      startLocal: noon,
      endLocal: noon.add(const Duration(hours: 1)),
    );

    await log(habit, 0, 1800);
    expect((await current(habit.id)).amountOn(day(0)), 3600);
    await log(habit, 0, 5400);
    await service.syncTimeHabitsForCourse(uid(), 'c', day(0));
    expect((await current(habit.id)).amountOn(day(0)), 5400);
    await log(habit, 0, 0);
    expect((await current(habit.id)).amountOn(day(0)), 3600);
  });

  test('studied time is never taken for typed time on an empty day', () async {
    final habit = await add(
      draft('Study', type: HabitType.time, target: 7200, courses: ['c']),
    );
    final now = DateTime.now();
    final noon = DateTime(now.year, now.month, now.day, 12);
    await Storage.addSession(
      courseId: 'c',
      startLocal: noon,
      endLocal: noon.add(const Duration(hours: 1)),
    );

    await service.syncTimeHabitsForCourse(uid(), 'c', day(0), knownDelta: 7200);

    expect((await current(habit.id)).amountOn(day(0)), 3600);
  });

  test('a limit counts its empty days in the stored streak', () async {
    final habit = await add(
      draft(
        'Coffee',
        type: HabitType.numeric,
        target: 2,
        comparator: HabitComparator.lessThan,
        start: day(3),
      ),
    );
    expect((await current(habit.id)).currentStreak, 4);
    await log(habit, 1, 3);
    expect((await current(habit.id)).currentStreak, 1);
  });

  test('a rename keeps a streak of weeks that start on sunday', () async {
    service.startsOnMonday = () => false;
    final now = DateTime.now();
    final sunday = now.weekday % 7 + 7;
    final habit = await add(
      draft(
        'Swim',
        frequency: HabitFrequencyType.repeatsInPeriod,
        period: HabitPeriod.week,
        goal: 2,
        start: day(sunday),
      ),
    );
    await log(habit, sunday, 1);
    await log(habit, sunday - 1, 1);
    expect((await current(habit.id)).currentStreak, 1);

    await service.editHabit(
      uid(),
      before: habit,
      after: habit.copyWith(name: 'Dive'),
    );

    expect((await current(habit.id)).currentStreak, 1);
  });
}
