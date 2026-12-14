import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/sync/device_claim.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/sync/habit_sync.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/session_sync.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_batches.dart';
import 'package:numer_app/core/data/sync/study_sync.dart';
import 'package:numer_app/core/data/sync/sync_parking.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/data/storage/terms_storage.dart';
import 'package:numer_app/core/data/sync/user_sync.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';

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

class _Online implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.wifi,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

class _RecordingCrashReporter implements CrashReporter {
  final errors = <Object>[];

  @override
  Future<void> init() async {}

  @override
  void recordError(Object error, StackTrace stack, {bool fatal = false}) =>
      errors.add(error);

  @override
  void setUser(String? uid) {}
}

LocalSession _session(String uid, String id, {int updatedAtMs = 1}) =>
    LocalSession(
      id: id,
      uid: uid,
      courseId: 'c1',
      startUtcMs: 1,
      endUtcMs: 2,
      seconds: 60,
      notes: 'private',
      createdAtMs: 1,
      updatedAtMs: updatedAtMs,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late RecordingFirestore firestore;
  late _RecordingCrashReporter crash;
  var userCount = 0;
  final db = LocalDatabase.instance;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('sync_robustness');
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

  setUp(() {
    firestore = RecordingFirestore();
    crash = _RecordingCrashReporter();
  });

  Future<(SyncService, String)> started({
    bool signedIn = true,
    bool bootstrap = false,
  }) async {
    final uid = 'robust${userCount++}';
    await Storage.configureForUser(uid);
    final service = SyncService(
      firestore: firestore,
      connectivity: _Offline(),
      crashReporter: crash,
      appBuild: 40,
      isSignedIn: () => signedIn,
    );
    await service.start(uid: uid, deviceId: 'device', bootstrap: bootstrap);
    return (service, uid);
  }

  test(
    'a rejected record is parked and the later collections go out',
    () async {
      final (service, uid) = await started();
      await db.putSession(_session(uid, 'bad'));
      await db.putSession(_session(uid, 'good'));
      await db.putGoal(LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1));
      firestore.rejected.add('users/$uid/sessions/bad');

      await service.pushDirty();

      expect(firestore.writesTo('users/$uid/sessions/good'), hasLength(1));
      expect(firestore.writesTo('users/$uid/goals/g1'), hasLength(1));
      expect(db.getSessionById('bad')!.dirty, isTrue);
      expect(db.dirtySessions().map((s) => s.id), ['bad']);
      expect(crash.errors.single, isA<SyncRecordRejected>());
      expect(crash.errors.single.toString(), contains('LocalSession:bad'));
      expect(crash.errors.single.toString(), isNot(contains('private')));
      expect(service.hasParkedRecords, isTrue);

      // parked until it changes
      final commits = firestore.commits;
      await service.pushDirty();
      expect(firestore.commits, commits);

      firestore.rejected.clear();
      db.getSessionById('bad')!.updatedAtMs = 2;
      await service.pushDirty();
      expect(db.getSessionById('bad')!.dirty, isFalse);
      expect(db.getMeta(ParkedWrites.metaKey), isEmpty);
      expect(service.hasParkedRecords, isFalse);
      await service.stop();
    },
  );

  test(
    'two first refusals with nothing accepted are parked and the rest goes out',
    () async {
      final (service, uid) = await started();
      await db.putSession(_session(uid, 'a'));
      await db.putSession(_session(uid, 'b'));
      await db.putGoal(LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1));
      firestore.rejected.addAll([
        'users/$uid/sessions/a',
        'users/$uid/sessions/b',
      ]);

      await service.pushDirty();

      expect(firestore.writesTo('users/$uid/goals/g1'), hasLength(1));
      expect(db.dirtySessions(), hasLength(2));
      expect(service.hasParkedRecords, isTrue);
      expect(crash.errors.whereType<SyncRecordRejected>(), hasLength(2));
      await service.stop();
    },
  );

  test(
    'two first refusals are parked even when nothing else is left',
    () async {
      final (service, uid) = await started();
      await db.putSession(_session(uid, 'a'));
      await db.putSession(_session(uid, 'b'));
      firestore.rejected.addAll([
        'users/$uid/sessions/a',
        'users/$uid/sessions/b',
      ]);

      await service.pushDirty();

      expect(service.hasParkedRecords, isTrue);
      await service.stop();
    },
  );

  test('three refusals with nothing accepted stop the push unparked', () async {
    final (service, uid) = await started();
    for (final id in ['a', 'b', 'c', 'd']) {
      await db.putSession(_session(uid, id));
      firestore.rejected.add('users/$uid/sessions/$id');
    }
    await db.putGoal(LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1));

    await expectLater(service.pushDirty(), throwsA(isA<SyncAccountRefused>()));

    expect(service.hasParkedRecords, isFalse);
    expect(db.dirtySessions(), hasLength(4));
    expect(firestore.writesTo('users/$uid/goals/g1'), isEmpty);
    // the batch and three single writes, not one per record
    expect(firestore.commits, 4);
    expect(crash.errors.whereType<SyncAccountRefused>(), hasLength(1));
    await service.stop();
  });

  test(
    'a refused user doc is a refused account: nothing parked, the rest waits',
    () async {
      final (service, uid) = await started();
      await Storage.setProfileName('Aru');
      await db.putSession(_session(uid, 's1'));
      firestore.rejected.add('users/$uid');

      await expectLater(
        service.pushDirty(),
        throwsA(isA<SyncAccountRefused>()),
      );
      await expectLater(
        service.pushDirty(),
        throwsA(isA<SyncAccountRefused>()),
      );

      expect(service.hasParkedRecords, isFalse);
      expect(firestore.writesTo('users/$uid/sessions/s1'), isEmpty);
      expect(db.userDocOrNull!.dirty, isTrue);
      // reported once, not on every push
      expect(crash.errors, hasLength(1));
      await service.stop();
    },
  );

  test(
    'a refused device claim stops the push and the pull still runs',
    () async {
      final uid = 'robust${userCount++}';
      await Storage.configureForUser(uid);
      await db.putSession(_session(uid, 's1'));
      firestore.rejected.add('users/$uid');
      firestore.pages['users/$uid/courses'] = [
        RecordedDoc('c1', {
          'name': 'Math',
          'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5),
        }),
      ];
      final service = SyncService(
        firestore: firestore,
        connectivity: _Online(),
        crashReporter: crash,
        appBuild: 40,
        isSignedIn: () => true,
      );

      await service.start(uid: uid, deviceId: 'device');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await service.syncNow(force: true);

      expect(db.getCourseById('c1')?.name, 'Math');
      expect(firestore.writesTo('users/$uid/sessions/s1'), isEmpty);
      expect(service.hasParkedRecords, isFalse);
      expect(service.lastError, contains('SyncAccountRefused'));
      await service.stop();
    },
  );

  test('nothing is parked once the account is signed out', () async {
    final (service, uid) = await started(signedIn: false);
    await db.putSession(_session(uid, 'bad'));
    await db.putSession(_session(uid, 'good'));
    firestore.rejected.add('users/$uid/sessions/bad');

    await expectLater(service.pushDirty(), throwsA(isA<SyncAccountRefused>()));

    expect(service.hasParkedRecords, isFalse);
    await service.stop();
  });

  test(
    'the push at sign-out skips a refused record and sends the rest',
    () async {
      final (service, uid) = await started();
      await db.putSession(_session(uid, 'bad'));
      await db.putSession(_session(uid, 'good'));
      await db.putGoal(LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1));
      firestore.rejected.add('users/$uid/sessions/bad');
      service.onBeforeStop = service.pushDirty;

      await service.stop();

      expect(firestore.writesTo('users/$uid/sessions/good'), hasLength(1));
      expect(firestore.writesTo('users/$uid/goals/g1'), hasLength(1));
      expect(db.getSessionById('bad')!.dirty, isTrue);
      expect(db.getMeta(ParkedWrites.metaKey), isNull);
    },
  );

  test(
    'the push at sign-out goes on even when every record is refused',
    () async {
      final (service, uid) = await started(signedIn: false);
      await db.putSession(_session(uid, 'a'));
      await db.putSession(_session(uid, 'b'));
      await db.putGoal(LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1));
      firestore.rejected.addAll([
        'users/$uid/sessions/a',
        'users/$uid/sessions/b',
      ]);
      service.onBeforeStop = service.pushDirty;

      await service.stop();

      expect(firestore.writesTo('users/$uid/goals/g1'), hasLength(1));
      expect(db.dirtySessions(), hasLength(2));
    },
  );

  test(
    'released parked records refused again are parked, not a stop',
    () async {
      var now = 1000;
      final (service, uid) = await started();
      for (final id in ['a', 'b']) {
        final session = _session(uid, id);
        await db.putSession(session);
        // parked a day ago, so retried now
        await ParkedWrites(db, crash, appBuild: 40, now: () => now).park(
          session,
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
          session.updatedAtMs,
        );
      }
      now += ParkedWrites.retryAfter.inMilliseconds;
      await db.putMeta(ParkedWrites.metaKey, {
        for (final MapEntry(:key, :value)
            in (db.getMeta(ParkedWrites.metaKey) as Map).entries)
          key: {...value as Map, 't': 0},
      });
      await db.putGoal(LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1));
      firestore.rejected.addAll([
        'users/$uid/sessions/a',
        'users/$uid/sessions/b',
      ]);

      await service.pushDirty();

      expect(firestore.writesTo('users/$uid/goals/g1'), hasLength(1));
      expect(service.hasParkedRecords, isTrue);
      await service.stop();
    },
  );

  test('a pulled copy replaces a parked record and releases it', () async {
    final (service, uid) = await started();
    await db.putSession(_session(uid, 'bad'));
    await db.putSession(_session(uid, 'good'));
    firestore.rejected.add('users/$uid/sessions/bad');
    await service.pushDirty();
    expect(service.hasParkedRecords, isTrue);

    await applyRemoteSession(
      db,
      uid: uid,
      id: 'bad',
      data: {
        'uid': uid,
        'deleted': true,
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5),
      },
    );
    await service.pullSince();

    expect(db.getSessionById('bad')!.dirty, isFalse);
    expect(db.getSessionById('bad')!.deleted, isTrue);
    expect(service.hasParkedRecords, isFalse);
    await service.stop();
  });

  test('a user doc push that goes through releases its parked entry', () async {
    final (service, uid) = await started();
    await Storage.setProfileName('Aru');
    firestore.rejected.add('users/$uid');
    // a malformed doc is the doc's own refusal, not the account's
    firestore.rejectCode = 'invalid-argument';
    await service.pushDirty();
    expect(service.hasParkedRecords, isTrue);

    firestore.rejected.clear();
    await Storage.setMajor('CS');
    await service.pushDirty();

    expect(service.hasParkedRecords, isFalse);
    await service.stop();
  });

  test('a parked record is retried after a day or an app update', () async {
    final (service, uid) = await started();
    final session = _session(uid, 'bad');
    await db.putSession(session);
    var now = 1000;
    ParkedWrites parking(int build) =>
        ParkedWrites(db, crash, appBuild: build, now: () => now);
    await parking(40).park(
      session,
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      session.updatedAtMs,
    );

    expect(parking(40).isParked(session), isTrue);
    expect(parking(41).isParked(session), isFalse);
    now += ParkedWrites.retryAfter.inMilliseconds;
    expect(parking(40).isParked(session), isFalse);
    await service.stop();
  });

  test('a malformed user doc is parked and the collections go out', () async {
    final (service, uid) = await started();
    await Storage.setProfileName('Aru');
    await db.putGoal(LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1));
    firestore.rejected.add('users/$uid');
    firestore.rejectCode = 'invalid-argument';

    await service.pushDirty();

    expect(firestore.writesTo('users/$uid/goals/g1'), hasLength(1));
    expect(db.userDocOrNull!.dirty, isTrue);
    expect(crash.errors.single.toString(), contains('user:$uid'));
    await service.stop();
  });

  Future<void> parkLocally(SyncEntity item) =>
      ParkedWrites(db, crash, appBuild: 40).park(
        item,
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
        item.updatedAtMs,
      );

  test('a pulled course heals a parked one, an edit made since wins', () async {
    final (service, uid) = await started();
    final course = LocalCourse(
      id: 'c1',
      uid: uid,
      name: 'Bad',
      day: '',
      start: '',
      end: '',
      colorValue: 0,
      updatedAtMs: 7,
    );
    await db.putCourse(course);
    await parkLocally(course);
    final edited = LocalCourse(
      id: 'c2',
      uid: uid,
      name: 'Mine',
      day: '',
      start: '',
      end: '',
      colorValue: 0,
      updatedAtMs: 7,
    );
    await db.putCourse(edited);
    await parkLocally(edited);
    edited.updatedAtMs = 8;
    Map<String, dynamic> remote(String name) => {
      'name': name,
      'updatedAt': Timestamp.fromMillisecondsSinceEpoch(9),
    };

    await applyRemoteCourse(db, uid: uid, id: 'c1', data: remote('Fixed'));
    await applyRemoteCourse(db, uid: uid, id: 'c2', data: remote('Theirs'));

    expect(db.getCourseById('c1')!.name, 'Fixed');
    expect(db.getCourseById('c1')!.dirty, isFalse);
    expect(db.getCourseById('c2')!.name, 'Mine');
    expect(db.getCourseById('c2')!.dirty, isTrue);
    final parked = db.getMeta(ParkedWrites.metaKey) as Map;
    expect(parked.keys, ['LocalCourse:c2']);
    await service.stop();
  });

  test('a pulled habit heals a parked one, an edit made since wins', () async {
    final (service, uid) = await started();
    await applyRemoteHabit(
      db,
      uid: uid,
      id: 'h1',
      data: {'n': 'old', 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5)},
    );
    await applyRemoteHabit(
      db,
      uid: uid,
      id: 'h2',
      data: {'n': 'old', 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5)},
    );
    for (final id in ['h1', 'h2']) {
      final habit = db.getHabitById(id)!
        ..name = 'bad'
        ..dirty = true
        ..updatedAtMs = 7;
      await habit.save();
      await parkLocally(habit);
    }
    db.getHabitById('h2')!.updatedAtMs = 8;

    for (final id in ['h1', 'h2']) {
      await applyRemoteHabit(
        db,
        uid: uid,
        id: id,
        data: {
          'n': 'fixed',
          'updatedAt': Timestamp.fromMillisecondsSinceEpoch(9),
        },
      );
    }

    expect(db.getHabitById('h1')!.name, 'fixed');
    expect(db.getHabitById('h2')!.name, 'bad');
    await service.stop();
  });

  test('a pushed record keeps the time of its edit', () async {
    final (service, uid) = await started();
    await db.putSession(_session(uid, 's1', updatedAtMs: 7));

    await service.pushDirty();

    final session = db.getSessionById('s1')!;
    expect(session.dirty, isFalse);
    expect(session.updatedAtMs, 7);
    await service.stop();
  });

  test('a clean habit takes the server whatever its local time', () async {
    final (service, uid) = await started();
    await applyRemoteHabit(
      db,
      uid: uid,
      id: 'h1',
      data: {'n': 'old', 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5)},
    );
    // a device clock far ahead
    db.getHabitById('h1')!.updatedAtMs = 9999999999999;

    await applyRemoteHabit(
      db,
      uid: uid,
      id: 'h1',
      data: {'n': 'new', 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(9)},
    );

    expect(db.getHabitById('h1')!.name, 'new');
    await service.stop();
  });

  test('the user doc sends only the fields edited here', () async {
    final (service, uid) = await started();
    await Storage.setProfileName('Aru');
    await service.pushDirty();
    await Storage.setMajor('CS');

    await service.pushDirty();

    final second = firestore.writesTo('users/$uid').last.data!;
    expect(second['major'], 'CS');
    expect(second.containsKey('profileName'), isFalse);
    await service.stop();
  });

  test('a pull merges another device edit into a dirty user doc', () async {
    final (service, uid) = await started();
    await Storage.setProfileName('Aru');
    await Storage.setMajor('CS');
    await service.pushDirty();
    await Storage.setProfileGoal('mine');
    firestore.docs['users/$uid'] = {
      'profileName': 'Aru',
      'displayName': 'Aru',
      'major': 'Physics',
      'updatedAt': Timestamp.fromMillisecondsSinceEpoch(
        DateTime.now().millisecondsSinceEpoch + 60000,
      ),
    };

    await service.pullSince();

    final doc = db.userDocOrNull!;
    expect(doc.major, 'Physics');
    expect(doc.profileGoal, 'mine');
    expect(doc.dirty, isTrue);

    await service.pushDirty();
    final sent = firestore.writesTo('users/$uid').last.data!;
    expect(sent['profileGoal'], 'mine');
    expect(sent.containsKey('major'), isFalse);
    await service.stop();
  });

  test(
    'terms accepted offline go out with their fields and server time',
    () async {
      final (service, uid) = await started();
      await Storage.setProfileName('Aru');
      await service.pushDirty();
      // accepted while the device had no network, sent once it is back
      await saveTermsAcceptance(uid, 2);
      final acceptedAt = db.userDocOrNull!.termsAcceptedAtMs!;

      await service.pushDirty();

      final sent = firestore.writesTo('users/$uid').last.data!;
      expect(sent['termsVersion'], 2);
      expect(
        sent['termsAcceptedAt'],
        Timestamp.fromMillisecondsSinceEpoch(acceptedAt),
      );
      expect(sent['termsAcceptedServerAt'], FieldValue.serverTimestamp());
      expect(sent.containsKey('profileName'), isFalse);
      expect(db.userDocOrNull!.dirty, isFalse);
      expect(db.getMeta(termsStampPendingMetaKey), isNull);

      await Storage.setMajor('CS');
      await service.pushDirty();
      final next = firestore.writesTo('users/$uid').last.data!;
      expect(next.keys.toSet(), {'major', 'updatedAt'});
      await service.stop();
    },
  );

  test(
    'terms accepted offline survive a pull of another device edit',
    () async {
      final (service, uid) = await started();
      await Storage.setProfileName('Aru');
      await service.pushDirty();
      await saveTermsAcceptance(uid, 2);
      firestore.docs['users/$uid'] = {
        'profileName': 'Aru',
        'displayName': 'Aru',
        'major': 'Physics',
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(
          DateTime.now().millisecondsSinceEpoch + 60000,
        ),
      };

      await service.pullSince();
      expect(db.userDocOrNull!.major, 'Physics');
      expect(db.userDocOrNull!.termsVersion, 2);
      expect(db.userDocOrNull!.dirty, isTrue);

      await service.pushDirty();
      final sent = firestore.writesTo('users/$uid').last.data!;
      expect(sent['termsVersion'], 2);
      expect(sent['termsAcceptedServerAt'], FieldValue.serverTimestamp());
      expect(sent.containsKey('major'), isFalse);
      await service.stop();
    },
  );

  Timestamp later() => Timestamp.fromMillisecondsSinceEpoch(
    DateTime.now().millisecondsSinceEpoch + 60000,
  );

  test('a field cleared here is cleared on the server too', () async {
    final (service, uid) = await started();
    await Storage.setProfileName('Aru');
    await Storage.setProfileContact('@aru');
    await service.pushDirty();
    await Storage.setProfileContact(null);

    await service.pushDirty();

    final sent = firestore.writesTo('users/$uid').last.data!;
    expect(sent['profileContact'], FieldValue.delete());
    expect(sent.containsKey('profileName'), isFalse);
    expect(sent.containsKey('avatarImageBase64'), isFalse);
    expect(sent.containsKey('termsAcceptedServerAt'), isFalse);
    await service.stop();
  });

  test('a field cleared here does not come back with a pull', () async {
    final (service, uid) = await started();
    await Storage.setProfileName('Aru');
    await Storage.setProfileContact('@aru');
    await service.pushDirty();
    await Storage.setProfileContact(null);
    firestore.docs['users/$uid'] = {
      'profileName': 'Aru',
      'profileContact': '@aru',
      'major': 'Physics',
      'updatedAt': later(),
    };

    await service.pullSince();

    expect(db.userDocOrNull!.profileContact, isNull);
    expect(db.userDocOrNull!.major, 'Physics');
    expect(db.userDocOrNull!.dirty, isTrue);
    await service.stop();
  });

  test('a user doc without a server time leaves the cursor alone', () async {
    final (service, uid) = await started();
    await Storage.setProfileName('Aru');
    await service.pushDirty();
    firestore.docs['users/$uid'] = {'profileName': 'Aru'};

    await service.pullSince();

    expect(db.syncStateForKey('user').lastPullMs, 0);
    await service.stop();
  });

  test(
    'terms accepted before the first pull of a new install go out',
    () async {
      final (service, uid) = await started(bootstrap: true);
      await saveTermsAcceptance(uid, 2);
      firestore.docs['users/$uid'] = {
        'profileName': 'Aru',
        'profileComplete': true,
        'updatedAt': later(),
      };

      await service.pullSince();
      expect(db.userDocOrNull!.termsVersion, 2);
      expect(db.userDocOrNull!.dirty, isTrue);

      await service.pushDirty();
      final sent = firestore.writesTo('users/$uid').last.data!;
      expect(sent['termsVersion'], 2);
      expect(sent['termsAcceptedServerAt'], FieldValue.serverTimestamp());
      await service.stop();
    },
  );

  test(
    'a dirty session keeps its edit whatever the device clock says',
    () async {
      final (service, uid) = await started();
      // edited on a device whose clock runs behind the server
      await db.putSession(_session(uid, 's1'));

      await applyRemoteSession(
        db,
        uid: uid,
        id: 's1',
        data: {
          'uid': uid,
          'courseId': 'other',
          'seconds': 5,
          'deleted': false,
          'updatedAt': Timestamp.fromMillisecondsSinceEpoch(50),
        },
      );

      expect(db.getSessionById('s1')!.courseId, 'c1');
      expect(db.getSessionById('s1')!.dirty, isTrue);
      await service.stop();
    },
  );

  FirebaseException refusal() =>
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

  Future<SyncService> online(
    String uid, {
    int Function()? now,
    int appBuild = 40,
  }) async {
    final service = SyncService(
      firestore: firestore,
      connectivity: _Online(),
      crashReporter: crash,
      appBuild: appBuild,
      isSignedIn: () => true,
      now: now,
    );
    await service.start(uid: uid, deviceId: 'device');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return service;
  }

  test(
    'records parked under an older build are parked again, push after push',
    () async {
      final (service, uid) = await started();
      final old = ParkedWrites(db, crash, appBuild: 39);
      for (var i = 0; i < 5; i++) {
        final session = _session(uid, 'bad$i');
        await db.putSession(session);
        await old.park(session, refusal(), session.updatedAtMs);
        firestore.rejected.add('users/$uid/sessions/bad$i');
      }

      for (var push = 0; push < 3; push++) {
        await db.putSession(_session(uid, 'good$push'));
        await db.putGoal(LocalGoal(id: 'g$push', uid: uid, updatedAtMs: 1));
        await service.pushDirty();
        expect(
          firestore.writesTo('users/$uid/sessions/good$push'),
          hasLength(1),
        );
        expect(firestore.writesTo('users/$uid/goals/g$push'), hasLength(1));
      }
      expect(service.hasParkedRecords, isTrue);
      await service.stop();
    },
  );

  test('an accepted claim makes first refusals the records own', () async {
    final uid = 'robust${userCount++}';
    await Storage.configureForUser(uid);
    for (final id in ['a', 'b', 'c']) {
      await db.putSession(_session(uid, id));
      firestore.rejected.add('users/$uid/sessions/$id');
    }

    final service = await online(uid);
    await service.pushDirty();

    expect(service.hasParkedRecords, isTrue);
    expect(crash.errors.whereType<SyncAccountRefused>(), isEmpty);
    await service.stop();
  });

  test('a refused claim is tried again after its wait', () async {
    final uid = 'robust${userCount++}';
    await Storage.configureForUser(uid);
    await db.putSession(_session(uid, 's1'));
    firestore.rejected.add('users/$uid');
    var now = 1000;

    final service = await online(uid, now: () => now);
    await expectLater(service.pushDirty(), throwsA(isA<SyncAccountRefused>()));
    firestore.rejected.clear();
    await expectLater(service.pushDirty(), throwsA(isA<SyncAccountRefused>()));
    now += DeviceClaim.firstRetry.inMilliseconds;
    await service.pushDirty();

    expect(firestore.writesTo('users/$uid/sessions/s1'), hasLength(1));
    await service.stop();
  });

  test('a first sign-in pulls while its claim is unanswered', () async {
    final uid = 'robust${userCount++}';
    firestore.unanswered.add('users/$uid');
    firestore.docs['users/$uid'] = {'profileName': 'Aru'};
    final service = SyncService(
      firestore: firestore,
      connectivity: _Online(),
      crashReporter: crash,
      isSignedIn: () => true,
    );

    await service
        .start(uid: uid, deviceId: 'device', bootstrap: true)
        .timeout(const Duration(seconds: 2));
    for (var i = 0; i < 50 && !service.hasPulledUser; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    expect(service.hasPulledUser, isTrue);
    expect(db.userDocOrNull?.profileName, 'Aru');
    await service.stop();
  });

  test('a record refused again after a day is parked again', () async {
    final uid = 'robust${userCount++}';
    await Storage.configureForUser(uid);
    var now = 1000;
    final service = await online(uid, now: () => now);
    await db.putSession(_session(uid, 'bad'));
    firestore.rejected.add('users/$uid/sessions/bad');

    await service.pushDirty();
    expect(service.hasParkedRecords, isTrue);
    final commits = firestore.commits;

    now += ParkedWrites.retryAfter.inMilliseconds;
    expect(service.hasParkedRecords, isFalse);
    await service.pushDirty();
    expect(firestore.commits, greaterThan(commits));
    expect(service.hasParkedRecords, isTrue);

    final retried = firestore.commits;
    await service.pushDirty();
    expect(firestore.commits, retried);
    expect(db.getSessionById('bad')!.dirty, isTrue);
    await service.stop();
  });

  test('a timed out push still pulls', () async {
    final uid = 'robust${userCount++}';
    await Storage.configureForUser(uid);
    final service = await online(uid);
    await db.putSession(_session(uid, 's1'));
    firestore.timedOut.add('users/$uid/sessions/s1');
    firestore.pages['users/$uid/courses'] = [
      RecordedDoc('c1', {
        'name': 'Math',
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5),
      }),
    ];

    await service.syncNow(force: true);

    expect(db.getCourseById('c1')?.name, 'Math');
    expect(service.lastError, contains('TimeoutException'));
    await service.stop();
  });

  test('an aborted push still pulls', () async {
    final uid = 'robust${userCount++}';
    await Storage.configureForUser(uid);
    final service = await online(uid);
    await db.putSession(_session(uid, 's1'));
    firestore.rejected.add('users/$uid/sessions/s1');
    firestore.rejectCode = 'aborted';
    firestore.pages['users/$uid/courses'] = [
      RecordedDoc('c1', {
        'name': 'Math',
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5),
      }),
    ];

    await service.syncNow(force: true);

    expect(db.getCourseById('c1')?.name, 'Math');
    expect(service.lastError, contains('aborted'));
    await service.stop();
  });

  test('the push at sign-out does not wait for an unanswered claim', () async {
    final uid = 'robust${userCount++}';
    await Storage.configureForUser(uid);
    firestore.unanswered.add('users/$uid');
    final service = await online(uid);
    await db.putSession(_session(uid, 's1'));
    service.onBeforeStop = service.pushDirty;

    await service.stop();

    expect(firestore.writesTo('users/$uid/sessions/s1'), hasLength(1));
  });

  test('a failed push for want of a network still pulls', () async {
    final uid = 'robust${userCount++}';
    await Storage.configureForUser(uid);
    final service = await online(uid);
    await db.putSession(_session(uid, 's1'));
    firestore.rejected.add('users/$uid/sessions/s1');
    firestore.rejectCode = 'unavailable';
    firestore.pages['users/$uid/courses'] = [
      RecordedDoc('c1', {
        'name': 'Math',
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5),
      }),
    ];

    await service.syncNow(force: true);

    expect(db.getCourseById('c1')?.name, 'Math');
    expect(service.lastError, contains('unavailable'));
    await service.stop();
  });

  test('only a remote copy written after the refusal heals it', () async {
    final (service, uid) = await started();
    final state = db.syncStateForKey('courses')..lastPullMs = 100;
    await db.putSyncState(state);
    await db.putCourse(
      LocalCourse(
        id: 'c1',
        uid: uid,
        name: 'Bad',
        day: '',
        start: '',
        end: '',
        colorValue: 0,
        updatedAtMs: 7,
      ),
    );
    firestore.rejected.add('users/$uid/courses/c1');
    await service.pushDirty();
    Map<String, dynamic> remote(int at) => {
      'name': 'Theirs',
      'updatedAt': Timestamp.fromMillisecondsSinceEpoch(at),
    };

    await applyRemoteCourse(db, uid: uid, id: 'c1', data: remote(90));
    expect(db.getCourseById('c1')!.name, 'Bad');
    await applyRemoteCourse(db, uid: uid, id: 'c1', data: remote(150));
    expect(db.getCourseById('c1')!.name, 'Theirs');
    await service.stop();
  });

  test('a pulled history entry heals a parked one', () async {
    final (service, uid) = await started();
    await applyRemoteHabit(
      db,
      uid: uid,
      id: 'h1',
      data: {'n': 'run', 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5)},
    );
    final entry = LocalHabitHistory(
      id: 'h1_2026-01-01',
      uid: uid,
      habitId: 'h1',
      dateKey: '2026-01-01',
      completedAtMs: 1,
      updatedAtMs: 7,
      value: 9,
    );
    await db.putHabitHistory(entry);
    await parkLocally(entry);

    await applyRemoteHabitHistory(
      db,
      uid: uid,
      habitId: 'h1',
      dateKey: '2026-01-01',
      data: {'v': 1, 'updatedAt': Timestamp.fromMillisecondsSinceEpoch(9)},
    );

    expect(db.getHabitHistoryById('h1_2026-01-01')!.value, 1);
    expect(db.getHabitHistoryById('h1_2026-01-01')!.dirty, isFalse);
    await service.stop();
  });

  test('a healed entry is not written back by a cached parked list', () async {
    final (service, uid) = await started();
    final healed = _session(uid, 'healed', updatedAtMs: 7);
    final other = _session(uid, 'other');
    await db.putSession(healed);
    final parking = ParkedWrites(db, crash, appBuild: 40);
    await parking.park(healed, refusal(), 7);

    await ParkedWrites.healedByRemote(db, healed, 9);
    await parking.park(other, refusal(), 1);

    final stored = db.getMeta(ParkedWrites.metaKey) as Map;
    expect(stored.keys, ['LocalSession:other']);
    await service.stop();
  });

  test('a course from another device keeps its minutes', () async {
    final (service, uid) = await started();
    await Storage.saveCourseMinutes({'other': 5});

    await applyRemoteCourse(
      db,
      uid: uid,
      id: 'c1',
      data: {
        'name': 'Math',
        'totalMinutes': 120,
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5),
      },
    );
    final minutes = await Storage.getCourseMinutes();
    await Storage.saveCourseMinutes(minutes);

    expect(minutes['c1'], 120);
    expect(db.getCourseById('c1')!.dirty, isFalse);

    await applyRemoteCourse(
      db,
      uid: uid,
      id: 'c1',
      data: {
        'name': 'Math',
        'totalMinutes': 150,
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(9),
      },
    );
    expect((await Storage.getCourseMinutes())['c1'], 150);
    await service.stop();
  });
}
