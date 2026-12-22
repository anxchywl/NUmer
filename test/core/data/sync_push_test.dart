import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/data/storage/terms_storage.dart';

class _FakeConnectivity implements Connectivity {
  _FakeConnectivity({required this.online});

  final bool online;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    online ? ConnectivityResult.wifi : ConnectivityResult.none,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

// ignore: subtype_of_sealed_class
class _FakeSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  _FakeSnapshot([this._data]);

  final Map<String, dynamic>? _data;

  @override
  bool get exists => _data != null;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeQueryDoc implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _FakeQueryDoc(this.id, this._data, {this.onRead});

  @override
  final String id;

  final Map<String, dynamic> _data;

  // runs on the first read, to switch accounts between two documents of one page
  void Function()? onRead;

  @override
  bool get exists => true;

  @override
  Map<String, dynamic> data() {
    final read = onRead;
    onRead = null;
    read?.call();
    return _data;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakePage implements QuerySnapshot<Map<String, dynamic>> {
  _FakePage(this.docs);

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocument implements DocumentReference<Map<String, dynamic>> {
  _FakeDocument(this.owner, this.path);

  final _FakeFirestore owner;

  @override
  final String path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _FakeCollection(owner, '$path/$name');

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) {
    if (data.containsKey('profileName')) owner.userSets++;
    // a user doc push, not the heartbeat, which writes the same document
    final isUserDoc = path.split('/').length == 2;
    if (isUserDoc && !data.containsKey('activeSession')) {
      owner.userDocs.add(data);
    }
    return owner.userWrite?.future ?? Future.value();
  }

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      owner.userGet?.future ?? Future.value(_FakeSnapshot());

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeCollection implements CollectionReference<Map<String, dynamic>> {
  _FakeCollection(this.owner, this.path);

  final _FakeFirestore owner;

  @override
  final String path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _FakeDocument(owner, '$path/$id');

  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) => this;

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) => this;

  @override
  Query<Map<String, dynamic>> limit(int limit) => this;

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      owner.pages[path]?.future ?? Future.value(_FakePage(const []));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeBatch implements WriteBatch {
  _FakeBatch(this.owner);

  final _FakeFirestore owner;

  @override
  void delete(DocumentReference document) {}

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {}

  @override
  Future<void> commit() {
    owner.commits++;
    return owner.ack.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  final ack = Completer<void>();
  Completer<void>? userWrite;
  Completer<DocumentSnapshot<Map<String, dynamic>>>? userGet;
  var userSets = 0;
  final userDocs = <Map<String, dynamic>>[];
  var commits = 0;
  final pages = <String, Completer<QuerySnapshot<Map<String, dynamic>>>>{};

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _FakeCollection(this, path);

  @override
  WriteBatch batch() => _FakeBatch(this);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late _FakeFirestore firestore;
  var userCount = 0;
  final db = LocalDatabase.instance;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('sync_push');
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

  setUp(() => firestore = _FakeFirestore());

  Future<(SyncService, String)> started({
    bool online = false,
    Future<void> Function(String uid)? before,
  }) async {
    final uid = 'user${userCount++}';
    await Storage.configureForUser(uid);
    await before?.call(uid);
    final service = SyncService(
      firestore: firestore,
      connectivity: _FakeConnectivity(online: online),
    );
    await service.start(uid: uid, deviceId: 'device');
    return (service, uid);
  }

  test(
    'a push acknowledged after stop reports nothing to the next run',
    () async {
      final (service, uid) = await started();
      await db.putGoal(LocalGoal(id: 'g1', uid: uid, updatedAtMs: 1));

      final push = service.pushDirty();
      await pumpEventQueue();
      await service.stop();
      firestore.ack.complete();
      await push;

      expect(service.lastPush, isNull);
      expect(db.syncStateForKey('courses').lastPushMs, 0);
    },
  );

  test('a deletion still waiting for the server is kept', () async {
    final (service, uid) = await started();
    await db.putSession(
      LocalSession(
        id: 's1',
        uid: uid,
        courseId: 'c1',
        startUtcMs: 1,
        endUtcMs: 2,
        seconds: 1,
        createdAtMs: 1,
        updatedAtMs: 1,
        deleted: true,
      ),
    );

    unawaited(service.pushDirty());
    await pumpEventQueue();
    await service.pushDirty();

    expect(db.getSessionById('s1')?.dirty, isTrue);
    firestore.ack.complete();
    await service.stop();
  });

  test('an unanswered user doc is not sent again', () async {
    final (service, _) = await started();
    firestore.userWrite = Completer<void>();
    await Storage.setProfileName('Aru');

    unawaited(service.pushDirty());
    await pumpEventQueue();
    await service.pushDirty();

    expect(firestore.userSets, 1);
    firestore.userWrite!.complete();
    firestore.ack.complete();
    await service.stop();
  });

  test('a user doc acknowledged after stop is left as it was', () async {
    final (service, _) = await started();
    firestore.userWrite = Completer<void>();
    await Storage.setProfileName('Aru');

    final push = service.pushDirty();
    await pumpEventQueue();
    await service.stop();
    firestore.userWrite!.complete();
    await push;

    expect(db.userDocOrNull!.dirty, isTrue);
    expect(db.syncStateForKey('user').lastPushMs, 0);
  });

  test('a pull page landing after an account switch is dropped', () async {
    final (service, uid) = await started(online: true);
    final page = Completer<QuerySnapshot<Map<String, dynamic>>>();
    firestore.pages['users/$uid/courses'] = page;
    unawaited(service.syncNow(force: true));
    await Future<void>.delayed(const Duration(milliseconds: 200));

    await service.start(uid: 'next-account', deviceId: 'device');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    page.complete(
      _FakePage([
        _FakeQueryDoc('c1', {'name': 'from the old account'}),
      ]),
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(db.currentUid, 'next-account');
    expect(db.courses(), isEmpty);
  });

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  LocalHabit habit(String uid, {bool resetPending = false}) => LocalHabit(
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
    resetPending: resetPending,
    dirty: resetPending,
  );

  _FakeQueryDoc history(String day, {void Function()? onRead}) => _FakeQueryDoc(
    day,
    {'v': 1, 'ts': Timestamp.fromMillisecondsSinceEpoch(1)},
    onRead: onRead,
  );

  test('an edit made while the user doc is sent stays dirty', () async {
    final (service, _) = await started();
    firestore.userWrite = Completer<void>();
    await Storage.setProfileName('Aru');

    final push = service.pushDirty();
    await pumpEventQueue();
    await Storage.setProfileName('Bek');
    firestore.userWrite!.complete();
    await push;

    expect(db.userDocOrNull!.profileName, 'Bek');
    expect(db.userDocOrNull!.dirty, isTrue);
    await service.stop();
  });

  test('the terms server time is sent until it is acknowledged', () async {
    final (service, uid) = await started();
    await saveTermsAcceptance(uid, 1);

    await service.pushDirty();
    await Storage.setProfileName('Aru');
    await service.pushDirty();

    expect(
      [for (final d in firestore.userDocs) d['termsAcceptedServerAt'] != null],
      [true, false],
    );
    await service.stop();
  });

  test('a user doc landing after stop is dropped', () async {
    late SyncService service;
    firestore.userGet = Completer();
    (service, _) = await started(online: true);
    await settle();

    await service.stop();
    firestore.userGet!.complete(
      _FakeSnapshot({
        'profileName': 'Old',
        'updatedAt': Timestamp.fromMillisecondsSinceEpoch(1000),
      }),
    );
    await settle();

    expect(db.userDocOrNull?.profileName, isNot('Old'));
  });

  test('a page stops at the document where the account changed', () async {
    late SyncService service;
    (service, _) = await started(
      online: true,
      before: (uid) async {
        firestore.pages['users/$uid/courses'] = Completer()
          ..complete(
            _FakePage([
              _FakeQueryDoc('c1', {
                'name': 'first',
              }, onRead: () => unawaited(service.stop())),
              _FakeQueryDoc('c2', {'name': 'second'}),
            ]),
          );
      },
    );
    await settle();

    expect(db.getCourseById('c2'), isNull);
  });

  test('habit history landing after stop is dropped', () async {
    final page = Completer<QuerySnapshot<Map<String, dynamic>>>();
    final (service, _) = await started(
      online: true,
      before: (uid) async {
        await db.putHabit(habit(uid)..dirty = false);
        firestore.pages['users/$uid/habits/h1/history'] = page;
      },
    );
    await settle();

    await service.stop();
    page.complete(_FakePage([history('day1')]));
    await settle();

    expect(db.getHabitHistoryById('h1_day1'), isNull);
  });

  test('habit history stops at the entry where the account changed', () async {
    late SyncService service;
    (service, _) = await started(
      online: true,
      before: (uid) async {
        await db.putHabit(habit(uid)..dirty = false);
        firestore.pages['users/$uid/habits/h1/history'] = Completer()
          ..complete(
            _FakePage([
              history('day1', onRead: () => unawaited(service.stop())),
              history('day2'),
            ]),
          );
      },
    );
    await settle();

    expect(db.getHabitHistoryById('h1_day2'), isNull);
  });

  test('a writer that outlives its account commits nothing', () async {
    final historyGet = Completer<QuerySnapshot<Map<String, dynamic>>>();
    final (service, _) = await started(
      before: (uid) async {
        await db.putHabit(habit(uid, resetPending: true));
        firestore.pages['users/$uid/habits/h1/history'] = historyGet;
      },
    );

    final push = service.pushDirty();
    await pumpEventQueue();
    await service.stop();
    historyGet.complete(_FakePage(const []));
    await push;

    expect(firestore.commits, 0);
  });
}
