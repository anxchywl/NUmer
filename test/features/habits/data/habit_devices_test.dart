import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/habits/habits.dart';

import '../../../core/data/merging_firestore.dart';
import '../habit_storage.dart';

// one user on two devices, each with its own storage, and the server between them
void main() {
  final uid = useHabitStorage();
  late MergingFirestore server;
  late LocalHabits service;
  late String phone;
  late String tablet;

  setUp(() {
    server = MergingFirestore();
    service = LocalHabits();
    phone = uid();
    tablet = '${uid()}-tablet';
  });

  Future<void> on(String device) => Storage.configureForUser(device);

  // pushes first and then pulls, as the app does when it is back online
  Future<void> sync(String device) async {
    await on(device);
    final sync = SyncService(
      firestore: server,
      connectivity: Online(),
      isSignedIn: () => true,
    );
    await sync.start(uid: device, deviceId: device);
    await sync.syncNow(force: true);
    expect(sync.lastError, isNull);
    await sync.stop();
  }

  Future<Habit?> seenOn(String device, String id) async {
    await on(device);
    return (await service.getHabits(
      device,
    )).where((h) => h.id == id).firstOrNull;
  }

  Future<void> log(String device, Habit habit, int ago, double value) async {
    await on(device);
    await service.toggleCompletion(
      userId: device,
      habit: habit,
      date: day(ago),
      completed: value > 0,
      value: value,
    );
  }

  // on both devices, with yesterday done
  Future<Habit> shared([Habit? habit]) async {
    await on(phone);
    final made = (await service.createHabit(phone, habit ?? draft('Read')))!;
    await log(phone, made, 1, 1);
    await sync(phone);
    await sync(tablet);
    return made;
  }

  Map<String, dynamic> remote(Habit habit) => server.read('habits/${habit.id}');

  group('a day taken back', () {
    test('stays so on this device, on another and on the server', () async {
      final habit = await shared();
      await log(phone, habit, 0, 1);
      await sync(phone);
      await sync(tablet);
      expect((await seenOn(tablet, habit.id))!.isDoneOn(day(0)), isTrue);

      await log(phone, habit, 0, 0);
      await sync(phone);
      await sync(tablet);

      for (final device in [phone, tablet]) {
        final seen = (await seenOn(device, habit.id))!;
        expect(seen.isDoneOn(day(0)), isFalse);
        expect(seen.isDoneOn(day(1)), isTrue);
      }
      expect((remote(habit)['l7'] as Map).keys, [dateKey(day(1))]);
    });

    test('can be done again', () async {
      final habit = await shared();
      await log(phone, habit, 1, 0);
      await sync(phone);
      await sync(tablet);
      await log(tablet, habit, 1, 1);
      await sync(tablet);
      await sync(phone);
      expect((await seenOn(phone, habit.id))!.isDoneOn(day(1)), isTrue);
      expect(remote(habit)['l7'], {dateKey(day(1)): 1.0});
    });

    test('heals a habit whose server copy still holds it', () async {
      final habit = await shared();
      await log(phone, habit, 1, 0);
      await sync(phone);
      // what 1.0.3 and earlier builds leave behind
      server.write('habits/${habit.id}', {
        'l7': {dateKey(day(1)): 1.0},
      });
      await sync(phone);
      await sync(tablet);
      for (final device in [phone, tablet]) {
        expect(
          (await seenOn(device, habit.id))!.isDoneOn(day(1)),
          isFalse,
          reason: device,
        );
      }

      await log(phone, habit, 2, 1);
      await sync(phone);
      expect((remote(habit)['l7'] as Map).keys, [dateKey(day(2))]);
    });
  });

  Future<void> edit(
    String device,
    Habit habit,
    Habit Function(Habit now) change,
  ) async {
    final now = (await seenOn(device, habit.id))!;
    await service.editHabit(device, before: now, after: change(now));
  }

  LocalHabit stored(Habit habit) =>
      LocalDatabase.instance.getHabitById(habit.id)!;

  group('a mark made offline', () {
    test('leaves the edit of another device alone', () async {
      final habit = await shared(
        draft('Read', type: HabitType.numeric, target: 1),
      );
      await edit(
        tablet,
        habit,
        (now) => now.copyWith(
          name: 'Read more',
          targetValue: 5,
          category: 'Health',
          color: Colors.teal,
          frequencyType: HabitFrequencyType.specificDays,
          frequencyPeriod: HabitPeriod.week,
          weekDays: {1, 2},
          endDate: day(-20),
        ),
      );
      await log(phone, habit, 0, 7);
      await sync(tablet);
      await sync(phone);
      await sync(tablet);

      for (final device in [phone, tablet]) {
        final seen = (await seenOn(device, habit.id))!;
        expect(seen.name, 'Read more');
        expect(seen.targetValue, 5);
        expect(seen.category, 'Health');
        expect(seen.color.toARGB32(), Colors.teal.toARGB32());
        expect(seen.weekDays, {1, 2});
        expect(seen.endDate, isNotNull);
        expect(seen.previousRules, hasLength(1));
        expect(seen.amountOn(day(0)), 7);
        expect(seen.isDoneOn(day(1)), isTrue);
      }
      expect(server.sent['habits/${habit.id}']!.last, {
        'st',
        'updatedAt',
        'l7.${dateKey(day(0))}',
      });
    });

    test('does not bring back a habit deleted elsewhere', () async {
      final habit = await shared();
      await on(tablet);
      await service.deleteHabit(tablet, habit.id);
      await log(phone, habit, 0, 1);
      await sync(tablet);
      await sync(phone);
      await sync(tablet);

      expect(remote(habit)['deleted'], isTrue);
      expect(await seenOn(phone, habit.id), isNull);
      expect(await seenOn(tablet, habit.id), isNull);
    });

    test('returns a habit that is gone from the server as a whole', () async {
      final habit = await shared();
      final other = await shared(draft('Swim'));
      // 1.0.3 deletes the document itself
      server.docs.remove('habits/${habit.id}');
      await log(phone, habit, 0, 1);
      await log(phone, other, 0, 1);
      await sync(phone);

      expect((remote(other)['l7'] as Map), hasLength(2));
      expect(remote(habit)['n'], 'Read');
      expect((remote(habit)['l7'] as Map), hasLength(2));
      expect((await seenOn(phone, habit.id))!.startDate, habit.startDate);
    });
  });

  group('an edit made offline', () {
    test('arrives beside one of other fields', () async {
      final habit = await shared(
        draft('Read', type: HabitType.numeric, target: 1),
      );
      await edit(tablet, habit, (now) => now.copyWith(targetValue: 5));
      await edit(phone, habit, (now) => now.copyWith(name: 'Books'));
      await sync(tablet);
      await sync(phone);
      await sync(tablet);
      for (final device in [phone, tablet]) {
        final seen = (await seenOn(device, habit.id))!;
        expect((seen.name, seen.targetValue), ('Books', 5));
        expect(seen.previousRules, hasLength(1));
      }
    });

    test('of the same field wins when it reaches the server last', () async {
      final habit = await shared();
      await edit(phone, habit, (now) => now.copyWith(name: 'Phone'));
      await edit(tablet, habit, (now) => now.copyWith(name: 'Tablet'));
      await sync(tablet);
      await sync(phone);
      await sync(tablet);
      expect((await seenOn(phone, habit.id))!.name, 'Phone');
      expect((await seenOn(tablet, habit.id))!.name, 'Phone');
    });

    test('never mixes the parts of two goals', () async {
      final habit = await shared(
        draft('Read', type: HabitType.numeric, target: 10),
      );
      await edit(
        tablet,
        habit,
        (now) => now.copyWith(type: HabitType.time, targetValue: 1800),
      );
      await edit(phone, habit, (now) => now.copyWith(targetValue: 20));
      await sync(tablet);
      await sync(phone);
      final seen = (await seenOn(phone, habit.id))!;
      expect((seen.type, seen.targetValue), (HabitType.numeric, 20));
    });

    test('deletes a habit that was edited elsewhere', () async {
      final habit = await shared();
      await edit(tablet, habit, (now) => now.copyWith(name: 'Tablet'));
      await on(phone);
      await service.deleteHabit(phone, habit.id);
      await sync(tablet);
      await sync(phone);
      await sync(tablet);
      expect(remote(habit)['deleted'], isTrue);
      expect(await seenOn(tablet, habit.id), isNull);
    });

    test('clears an end date everywhere', () async {
      final habit = await shared(draft('Read', end: day(-9)));
      await edit(phone, habit, (now) => now.copyWith(endDate: null));
      await sync(phone);
      await sync(tablet);
      expect((await seenOn(tablet, habit.id))!.endDate, isNull);
    });
  });

  test('a reset waiting on this device still empties the server', () async {
    final habit = await shared();
    await on(phone);
    final resetAtMs = DateTime.now().millisecondsSinceEpoch;
    final db = LocalDatabase.instance;
    await db.habitHistoryBox.clear();
    await db.putHabit(
      stored(habit)
        ..last7Json = '{}'
        ..resetAtMs = resetAtMs
        ..resetPending = true
        ..updatedAtMs = resetAtMs
        ..dirty = true,
    );
    await sync(phone);
    expect(remote(habit)['l7'], isEmpty);
    expect(remote(habit)['rs'], isA<Timestamp>());
    expect(remote(habit)['n'], 'Read');
    expect(
      server.docs.keys.where((path) => path.contains('/history/')),
      isEmpty,
    );
  });

  test(
    'a change undone after a refused push is undone on the server',
    () async {
      final habit = await shared();
      final path = 'habits/${habit.id}';
      await edit(phone, habit, (now) => now.copyWith(name: 'Books'));
      server.failing[path] = 'permission-denied';
      await sync(phone);
      // the refused write may still have arrived
      server.failing.clear();
      server.write(path, {'n': 'Books'});
      await edit(phone, habit, (now) => now.copyWith(name: 'Read'));
      await sync(phone);
      expect(remote(habit)['n'], 'Read');
    },
  );

  group('a habit stored by an older build', () {
    Future<void> forget(Habit habit, {required bool isDirty}) async {
      await on(phone);
      await LocalDatabase.instance.putHabit(
        stored(habit)
          ..syncedJson = null
          ..dirty = isDirty,
      );
      await on(tablet);
      await on(phone);
    }

    test('sends only a change made since', () async {
      final habit = await shared();
      await forget(habit, isDirty: false);
      await edit(tablet, habit, (now) => now.copyWith(name: 'Tablet'));
      await sync(tablet);
      await log(phone, habit, 0, 1);
      await sync(phone);
      expect(remote(habit)['n'], 'Tablet');
      expect((remote(habit)['l7'] as Map), hasLength(2));
    });

    test('sends all it has when it waits already, but no revival', () async {
      final habit = await shared();
      await edit(phone, habit, (now) => now.copyWith(name: 'Phone'));
      await forget(habit, isDirty: true);
      await sync(phone);
      expect(remote(habit)['n'], 'Phone');

      await on(tablet);
      await sync(tablet);
      await service.deleteHabit(tablet, habit.id);
      await sync(tablet);
      await log(phone, habit, 0, 1);
      await forget(habit, isDirty: true);
      await sync(phone);
      expect(remote(habit)['deleted'], isTrue);
      expect(await seenOn(phone, habit.id), isNull);
    });
  });

  group('the dates of a habit', () {
    // midnight of that day in a zone five hours further east
    Timestamp east(DateTime day) =>
        Timestamp.fromDate(day.startOfDay.subtract(const Duration(hours: 5)));

    Future<Habit> madeInTheEast() async {
      final habit = await shared(draft('Read', end: day(0)));
      final (start, end) = (east(day(30)), east(day(0)));
      server.write('habits/${habit.id}', {
        'sd': start,
        'ed': end,
        'dk': [
          dateKey(day(30)),
          start.millisecondsSinceEpoch,
          dateKey(day(0)),
          end.millisecondsSinceEpoch,
        ],
      });
      await sync(phone);
      return (await seenOn(phone, habit.id))!;
    }

    test('stay the same days further west', () async {
      final habit = await madeInTheEast();
      expect(habit.startDate, day(30).startOfDay);
      expect(habit.endDate, day(0).startOfDay);
      expect(habit.isScheduledFor(day(0)), isTrue);
      expect(habit.isScheduledFor(day(-1)), isFalse);
    });

    test('keep their moments when something else is edited', () async {
      final habit = await madeInTheEast();
      await edit(phone, habit, (now) => now.copyWith(name: 'Books'));
      await sync(phone);
      expect(remote(habit)['n'], 'Books');
      expect(remote(habit)['ed'], east(day(0)));
    });

    test('are sent beside the moments and read on another device', () async {
      final habit = await shared(draft('Read', end: day(-3)));
      expect(
        remote(habit)['dk'],
        containsAll([dateKey(day(30)), dateKey(day(-3))]),
      );
      await edit(phone, habit, (now) => now.copyWith(endDate: day(-5)));
      await sync(phone);
      await sync(tablet);
      expect(remote(habit)['dk'], contains(dateKey(day(-5))));
      expect(
        dateKey((await seenOn(tablet, habit.id))!.endDate!),
        dateKey(day(-5)),
      );
    });

    test('follow an older version that changes only the moments', () async {
      final habit = await madeInTheEast();
      server.write('habits/${habit.id}', {
        'ed': Timestamp.fromDate(day(-7).startOfDay),
      });
      await sync(phone);
      final seen = (await seenOn(phone, habit.id))!;
      expect(seen.endDate, day(-7).startOfDay);
      expect(seen.startDate, day(30).startOfDay);
    });
  });

  group('an own category', () {
    HabitCategory own(String id, String name) => HabitCategory(
      id: id,
      name: name,
      color: const Color(0xFF123456),
      iconCodePoint: Icons.star.codePoint,
    );
    Future<List<HabitCategory>> onDevice(String device) async {
      await on(device);
      return service.getCategories(device).first;
    }

    Future<List<String>> names(String device) async => [
      for (final category in await onDevice(device)) category.name,
    ];

    test('reaches another device in the order it was made', () async {
      await on(phone);
      await service.createCategory(phone, own('2', 'Music'));
      await service.createCategory(phone, own('1', 'Garden'));
      await sync(phone);
      await sync(tablet);
      expect(await names(tablet), ['Music', 'Garden']);
      final music = (await onDevice(tablet)).first;
      expect(music.color, const Color(0xFF123456));
      expect(music.iconCodePoint, Icons.star.codePoint);
    });

    test('that is deleted goes from every device', () async {
      await on(phone);
      await service.createCategory(phone, own('1', 'Garden'));
      await sync(phone);
      await sync(tablet);
      await on(tablet);
      await service.deleteCategory(tablet, '1');
      await sync(tablet);
      await sync(phone);
      expect(await names(phone), isEmpty);
      expect(await names(tablet), isEmpty);
    });

    test('kept by an older version is sent once and not lost', () async {
      await on(phone);
      await LocalDatabase.instance.putMeta('habit_categories_v1', [
        {
          'id': '1',
          'name': 'Garden',
          'color': 0xFF123456,
          'iconCodePoint': Icons.star.codePoint,
          'isCustom': true,
        },
      ]);
      await Storage.closeForSignOut();
      expect(await names(phone), ['Garden']);
      expect(LocalDatabase.instance.getMeta('habit_categories_v1'), isNull);
      await sync(phone);
      expect(await names(tablet), isEmpty);
      await sync(tablet);
      expect(await names(tablet), ['Garden']);
    });

    test('shows in an open form when a sync brings it', () async {
      await on(phone);
      final seen = <int>[];
      final watch = service
          .getCategories(phone)
          .listen((all) => seen.add(all.length));
      server.write('habit_categories/1', {
        'name': 'Garden',
        'color': 0xFF123456,
        'iconCodePoint': 1,
        'createdAt': 1,
        'deleted': false,
      });
      await sync(phone);
      await pumpEventQueue();
      expect(seen.last, 1);
      await watch.cancel();
    });
  });
}
