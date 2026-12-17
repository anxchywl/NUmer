import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/class_plan_storage.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/auth/data/local_user_data.dart';

import '../../../features/habits/habit_storage.dart';
import '../merging_firestore.dart';

void main() {
  final uid = useHabitStorage();
  late MergingFirestore server;

  setUp(() => server = MergingFirestore());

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
}
