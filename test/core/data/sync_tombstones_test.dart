import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/session_sync.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';

import 'recording_firestore.dart';

class _Offline implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.none,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

LocalHabit _habit(String uid, {bool deleted = false}) => LocalHabit(
  id: 'h1',
  uid: uid,
  updatedAtMs: 1,
  name: 'read',
  colorValue: 0,
  iconCodePoint: 0,
  category: 'study',
  typeIndex: 0,
  targetValue: 1,
  comparatorIndex: 0,
  frequencyTypeIndex: 0,
  weekDays: const [],
  intervalDays: 1,
  startDateMs: 1,
  totalCompletions: 0,
  currentStreak: 0,
  longestStreak: 0,
  sortOrder: 0,
  last7Json: '',
  archived: false,
  createdAtMs: 1,
  connectedCourseIds: const [],
  dirty: true,
  deleted: deleted,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late RecordingFirestore firestore;
  var userCount = 0;
  final db = LocalDatabase.instance;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('sync_tombstones');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  setUp(() => firestore = RecordingFirestore());

  Future<(SyncService, String)> started() async {
    final uid = 'tomb${userCount++}';
    await Storage.configureForUser(uid);
    final service = SyncService(firestore: firestore, connectivity: _Offline());
    await service.start(uid: uid, deviceId: 'device');
    return (service, uid);
  }

  test('a deleted session goes out without its notes or course', () async {
    final (service, uid) = await started();
    await db.putSession(
      LocalSession(
        id: 's1',
        uid: uid,
        courseId: 'c1',
        startUtcMs: 1,
        endUtcMs: 2,
        seconds: 60,
        notes: 'private',
        createdAtMs: 1,
        updatedAtMs: 1,
        dirty: true,
        deleted: true,
      ),
    );

    await service.pushDirty();

    final write = firestore.writesTo('users/$uid/sessions/s1').single;
    final kept = {
      for (final MapEntry(:key, :value) in write.data!.entries)
        if (value is! FieldValue || key == 'updatedAt') key,
    };
    expect(kept, {'uid', 'deleted', 'updatedAt'});
    expect(write.data!['deleted'], isTrue);
    for (final key in ['notes', 'courseId', 'seconds', 'startUtc']) {
      expect(write.data![key], FieldValue.delete());
    }
    expect(db.getSessionById('s1'), isNull);
    await service.stop();
  });

  test('a deleted goal stays on the server as deleted', () async {
    final (service, uid) = await started();
    await db.putGoal(
      LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1, deleted: true),
    );

    await service.pushDirty();

    final write = firestore.writesTo('users/$uid/goals/g1').single;
    expect(write.delete, isFalse);
    expect(write.data!['deleted'], isTrue);
    await service.stop();
  });

  test('a deleted habit stays as deleted and takes its history', () async {
    final (service, uid) = await started();
    await db.putHabit(_habit(uid, deleted: true));
    await db.putHabitHistory(
      LocalHabitHistory(
        id: 'h1_2026-01-01',
        uid: uid,
        habitId: 'h1',
        dateKey: '2026-01-01',
        completedAtMs: 1,
        updatedAtMs: 1,
        dirty: true,
        deleted: true,
      ),
    );
    firestore.pages['users/$uid/habits/h1/history'] = [
      RecordedDoc('2026-01-01', {'v': 1}),
    ];

    await service.pushDirty();

    final habitWrite = firestore.writesTo('users/$uid/habits/h1').single;
    expect(habitWrite.delete, isFalse);
    expect(habitWrite.data!['deleted'], isTrue);
    expect(
      firestore
          .writesTo('users/$uid/habits/h1/history/2026-01-01')
          .single
          .delete,
      isTrue,
    );
    expect(db.getHabitHistoryById('h1_2026-01-01')!.dirty, isFalse);
    await service.stop();
  });

  test('a pulled session tombstone keeps the local fields', () async {
    final (service, uid) = await started();
    await db.putSession(
      LocalSession(
        id: 's1',
        uid: uid,
        courseId: 'c1',
        startUtcMs: 5000,
        endUtcMs: 6000,
        seconds: 1,
        createdAtMs: 1,
        updatedAtMs: 1,
        dirty: false,
      ),
    );

    await applyRemoteSession(
      db,
      uid: uid,
      id: 's1',
      data: {
        'uid': uid,
        'deleted': true,
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(10),
      },
    );

    final session = db.getSessionById('s1')!;
    expect(session.deleted, isTrue);
    expect(session.startUtcMs, 5000);
    expect(db.sessions(), isEmpty);
    await service.stop();
  });

  test('a pulled goal tombstone clears the course goal', () async {
    final (service, uid) = await started();
    await db.putCourse(
      LocalCourse(
        id: 'c1',
        uid: uid,
        name: 'Math',
        day: '',
        start: '',
        end: '',
        colorValue: 0,
        goalHours: 4,
        updatedAtMs: 1,
      ),
    );

    await applyRemoteGoal(
      db,
      uid: uid,
      id: 'c1',
      data: {
        'hours': 4,
        'deleted': true,
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(10),
      },
    );

    expect(db.getGoalById('c1')!.deleted, isTrue);
    expect(db.getCourseById('c1')!.goalHours, isNull);
    await service.stop();
  });
}
