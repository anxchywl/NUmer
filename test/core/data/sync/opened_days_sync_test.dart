import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';

import '../../../time_zones/session_storage.dart';
import '../recording_firestore.dart';

class _Offline implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.none,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useSessionStorage();
  final db = LocalDatabase.instance;
  late RecordingFirestore firestore;
  late SyncService sync;
  late String uid;
  late String meta;

  setUp(() async {
    uid = db.currentUid!;
    meta = 'users/$uid/meta';
    firestore = RecordingFirestore();
    sync = SyncService(firestore: firestore, connectivity: _Offline());
    await sync.start(uid: uid, deviceId: 'phone');
  });

  tearDown(() async {
    await sync.stop();
    sync.dispose();
  });

  test('push uses a year-scoped array union once per new date', () async {
    final day = DateTime(2026, 12, 31);
    await db.recordOpenedDay(uid, day);
    await sync.pushNow();
    expect(firestore.writesTo('$meta/openedDays-2026'), isEmpty);

    await sync.pushDirty();
    await db.recordOpenedDay(uid, day);
    await sync.pushDirty();
    final write = firestore.writesTo('$meta/openedDays-2026').single;
    expect(write.merge, isTrue);
    expect(write.data, {
      'days': FieldValue.arrayUnion([20261231]),
    });
    expect(db.dirtyOpenedDays(), isEmpty);

    await db.recordOpenedDay(uid, DateTime(2027, 1, 1));
    await sync.pushDirty();
    expect(firestore.writesTo('$meta/openedDays-2027').single.data, {
      'days': FieldValue.arrayUnion([20270101]),
    });
  });

  test(
    'pull adds another device’s dates and leaves pending dates intact',
    () async {
      await db.recordOpenedDay(uid, DateTime(2027, 1, 2));
      firestore.pages[meta] = [
        RecordedDoc('openedDays-2026', {
          'days': [20261231],
        }),
        RecordedDoc('openedDays-2027', {
          'days': [20270101, 20270102, 'invalid'],
        }),
      ];
      await sync.pullSince(full: true);
      expect(db.openedDays(), {20261231, 20270101, 20270102});
      expect(db.dirtyOpenedDays().keys, {20270102});
      await sync.pushDirty();
      expect(db.dirtyOpenedDays(), isEmpty);
      expect(db.openedDays(), {20261231, 20270101, 20270102});
    },
  );

  test('an unacknowledged write stays pending for the next sync', () async {
    final path = '$meta/openedDays-2026';
    await db.recordOpenedDay(uid, DateTime(2026, 12, 31));
    firestore.timedOut.add(path);
    await expectLater(sync.pushDirty(), throwsA(isA<TimeoutException>()));
    expect(db.dirtyOpenedDays().keys, {20261231});

    firestore.timedOut.clear();
    await sync.pushDirty();
    expect(firestore.writesTo(path), hasLength(1));
    expect(db.dirtyOpenedDays(), isEmpty);
  });
}
