import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/data/sync_service.dart';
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
}
