import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/class_plan_storage.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/auth/data/local_user_data.dart';
import 'package:numer_app/features/schedule/data/class_plans.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../features/habits/habit_storage.dart';
import '../../../features/schedule/schedule_fixture.dart';
import '../merging_firestore.dart';

void main() {
  final uid = useHabitStorage();
  late MergingFirestore server;

  setUp(() {
    server = MergingFirestore();
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> sync(String device) async {
    await Storage.configureForUser(device);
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

  test('a chosen week reaches another device and goes from it again', () async {
    final (phone, tablet) = (uid(), '${uid()}-tablet');
    await ClassPlanStorage.put('826', '[1]');
    expect(hasUnsyncedChanges(LocalDatabase.instance), isTrue);
    await sync(phone);
    expect(LocalDatabase.instance.dirtyClassPlans(), isEmpty);
    expect(server.read('classPlans/826')['picks'], '[1]');

    await sync(tablet);
    expect(ClassPlanStorage.picksOf('826'), '[1]');
    await ClassPlanStorage.put('826', null);
    await sync(tablet);
    await sync(phone);
    expect(ClassPlanStorage.picksOf('826'), isNull);
  });

  test('the newer choice wins and an equal one is no change', () async {
    final (phone, tablet) = (uid(), '${uid()}-tablet');
    await ClassPlanStorage.put('826', '[1]');
    await sync(phone);
    await ClassPlanStorage.put('826', '[1]');
    expect(LocalDatabase.instance.dirtyClassPlans(), isEmpty);
    await sync(tablet);
    await ClassPlanStorage.put('826', '[2]');
    await sync(tablet);
    await sync(phone);
    expect(ClassPlanStorage.picksOf('826'), '[2]');
  });

  test(
    'a variant deleted during upload stays dirty for the next push',
    () async {
      final phone = uid();
      final service = SyncService(
        firestore: server,
        connectivity: Online(),
        isSignedIn: () => true,
      );
      addTearDown(service.stop);
      await service.start(uid: phone, deviceId: phone);
      await service.syncNow(force: true);
      await ClassPlanStorage.put('826~2', '[1]');
      server.afterCommit = () async {
        if (!server.docs.containsKey('classPlans/826~2')) return;
        server.afterCommit = null;
        await ClassPlanStorage.put('826~2', null);
      };
      await service.pushDirty();
      expect(ClassPlanStorage.picksOf('826~2'), isNull);
      expect(LocalDatabase.instance.dirtyClassPlans().single.deleted, isTrue);
      await service.pushDirty();
      expect(server.read('classPlans/826~2')['deleted'], isTrue);
    },
  );

  test(
    'schedules use stable ids, keep empty weeks and sync tombstones',
    () async {
      final (phone, tablet) = (uid(), '${uid()}-tablet');
      final plans = StoredClassPlans();
      addTearDown(plans.dispose);
      await plans.save('826', [physicsPick]);
      final b = (await plans.add('826', [algebraPick]))!;
      final c = (await plans.add('826', [physicsPick]))!;
      final d = (await plans.add('826', [physicsPick]))!;
      expect([b, c, d], ['826~2', '826~3', '826~4']);

      await plans.remove('826', b);
      expect(plans.idsOf('826'), ['826', c, d]);
      final copy = (await plans.add('826', [algebraPick]))!;
      expect(copy, '826~5');
      await plans.save(c, []);
      expect(ClassPlanStorage.picksOf(c), '[]');
      await sync(phone);
      expect(server.read('classPlans/$b')['deleted'], isTrue);
      expect(server.read('classPlans/$copy')['deleted'], isFalse);

      await sync(tablet);
      final onTablet = StoredClassPlans();
      addTearDown(onTablet.dispose);
      expect(onTablet.idsOf('826'), ['826', c, d, copy]);
      expect(onTablet.picksOf('826'), [physicsPick]);
      expect(onTablet.picksOf(copy), [algebraPick]);
      for (final id in ['826', c, d, copy]) {
        await onTablet.remove('826', id);
      }
      expect(onTablet.idsOf('826'), isEmpty);
      await sync(tablet);
      await sync(phone);
      expect(plans.idsOf('826'), isEmpty);
    },
  );

  test(
    'a name travels with its week and stays when the week changes',
    () async {
      final (phone, tablet) = (uid(), '${uid()}-tablet');
      final plans = StoredClassPlans();
      addTearDown(plans.dispose);
      await plans.save('826', [physicsPick]);
      expect(plans.nameOf('826'), isEmpty);
      await plans.rename('826', 'Plan A');
      await plans.save('826', [algebraPick]);
      await sync(phone);
      await sync(tablet);
      final onTablet = StoredClassPlans();
      addTearDown(onTablet.dispose);
      expect(onTablet.nameOf('826'), 'Plan A');
      expect(onTablet.picksOf('826'), [algebraPick]);
      await onTablet.rename('826', '');
      expect(ClassPlanStorage.picksOf('826'), startsWith('['));
    },
  );

  test(
    'the device selection is per account and term and clears on sign-out',
    () async {
      final firstUid = uid();
      final phone = StoredClassPlans();
      addTearDown(phone.dispose);
      await phone.save('826', [physicsPick]);
      final b = (await phone.add('826', [algebraPick]))!;
      await phone.select('826', b);
      await phone.save('827', [physicsPick]);
      final otherTerm = (await phone.add('827', [algebraPick]))!;
      await phone.select('827', otherTerm);
      expect(phone.selectedOf('826'), b);

      final reopened = StoredClassPlans();
      addTearDown(reopened.dispose);
      await Future<void>.delayed(Duration.zero);
      expect(reopened.selectedOf('826'), b);
      expect(reopened.selectedOf('827'), otherTerm);

      await Storage.configureForUser('$firstUid-other');
      final other = StoredClassPlans();
      addTearDown(other.dispose);
      await other.save('826', [algebraPick]);
      expect(other.selectedOf('826'), isNull);
      expect(phone.idsOf('826'), isEmpty);
      await phone.select('826', b);
      await phone.remove('826', '826');
      await phone.save('826', [physicsPick]);
      expect(other.picksOf('826'), [algebraPick]);

      await Storage.configureForUser(firstUid);
      await closeLocalUserData(firstUid, erase: false);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(ClassPlanStorage.choiceKey(firstUid)), isFalse);
      await Storage.configureForUser(firstUid);
      final afterSignOut = StoredClassPlans();
      addTearDown(afterSignOut.dispose);
      await Future<void>.delayed(Duration.zero);
      expect(afterSignOut.selectedOf('826'), isNull);
      expect(afterSignOut.idsOf('826'), ['826', b]);
    },
  );
}
