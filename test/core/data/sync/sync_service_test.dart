import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';

class _FakeConnectivity implements Connectivity {
  var online = true;
  final changes = StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    online ? ConnectivityResult.wifi : ConnectivityResult.none,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;
}

class _FakeDatabase implements LocalDatabase {
  @override
  String? currentUid;

  @override
  Future<void> openForUser(String uid) async => currentUid = uid;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocument implements DocumentReference<Map<String, dynamic>> {
  _FakeDocument(this.owner);

  final _FakeFirestore owner;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async =>
      owner.events.add('claim');

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    owner.events.add('listen');
    return const Stream.empty();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeCollection implements CollectionReference<Map<String, dynamic>> {
  _FakeCollection(this.owner);

  final _FakeFirestore owner;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _FakeDocument(owner);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  final events = <String>[];

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      _FakeCollection(this);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// keeps the real scheduling and replaces only the remote work
class _RecordingSyncService extends SyncService {
  _RecordingSyncService(this.firestore, this.connectivity)
    : super(
        firestore: firestore,
        connectivity: connectivity,
        database: _FakeDatabase(),
      );

  final _FakeFirestore firestore;
  final _FakeConnectivity connectivity;

  final calls = <String>[];
  Completer<void>? pushGate;

  @override
  Future<void> pushDirty() async {
    calls.add('push');
    await pushGate?.future;
  }

  @override
  Future<int> pullSince({bool full = false}) async {
    calls.add(full ? 'full pull' : 'pull');
    lastPull = DateTime.now();
    return 0;
  }
}

void main() {
  late _RecordingSyncService service;

  setUp(
    () =>
        service = _RecordingSyncService(_FakeFirestore(), _FakeConnectivity()),
  );

  Future<void> startReturningUser() async {
    await service.start(uid: 'user', deviceId: 'device');
    await pumpEventQueue();
  }

  Completer<void> holdNextPush() {
    service.calls.clear();
    return service.pushGate = Completer<void>();
  }

  test('a returning user pulls once on a cold start', () async {
    await startReturningUser();

    expect(service.calls, ['push', 'pull']);
  });

  test('a local change after the launch pull only pushes', () async {
    await startReturningUser();
    service.calls.clear();

    await service.pushNow();
    await service.syncNow();

    expect(service.calls, ['push', 'push']);
  });

  test('a full sync requested during a push runs after it', () async {
    await startReturningUser();
    final gate = holdNextPush();

    final push = service.pushNow();
    var synced = false;
    final sync = service.syncNow(full: true).then((_) => synced = true);
    await pumpEventQueue();
    expect(service.calls, ['push']);
    expect(synced, isFalse);

    gate.complete();
    await Future.wait([push, sync]);

    expect(service.calls, ['push', 'push', 'full pull']);
  });

  test('a push requested during a push completes after the rerun', () async {
    await startReturningUser();
    final gate = holdNextPush();

    final first = service.pushNow();
    var rerun = false;
    final second = service.pushNow().then((_) => rerun = true);
    await pumpEventQueue();
    expect(rerun, isFalse);

    gate.complete();
    await Future.wait([first, second]);

    expect(service.calls, ['push', 'push']);
  });

  test('stop drops the queued sync and releases its caller', () async {
    await startReturningUser();
    final gate = holdNextPush();

    final push = service.pushNow();
    final queued = service.syncNow(full: true);
    await service.stop();
    await queued;
    gate.complete();
    await push;

    expect(service.calls, ['push']);
  });

  test('a stopped service does not save again before stopping', () async {
    var saves = 0;
    service.onBeforeStop = () async => saves++;

    await service.stop();

    expect(saves, 0);
  });

  testWidgets('stop does not wait for a save that never ends', (tester) async {
    await tester.runAsync(startReturningUser);
    service.onBeforeStop = () => Completer<void>().future;
    var stopped = false;

    unawaited(service.stop().then((_) => stopped = true));
    await tester.pump(const Duration(seconds: 6));
    await tester.runAsync(pumpEventQueue);

    expect(stopped, isTrue);
  });

  test(
    'a reconnect after an offline launch claims, pushes and pulls new changes',
    () async {
      service.connectivity.online = false;
      await startReturningUser();
      expect(service.firestore.events, isEmpty);

      service.connectivity.changes.add([ConnectivityResult.wifi]);
      await pumpEventQueue();

      expect(service.firestore.events, ['claim', 'listen']);
      expect(service.calls, ['push', 'pull']);
    },
  );

  test('a later reconnect pushes what was saved offline', () async {
    await startReturningUser();
    service.calls.clear();

    service.connectivity.changes.add([ConnectivityResult.none]);
    service.connectivity.changes.add([ConnectivityResult.wifi]);
    await pumpEventQueue();

    expect(service.calls, ['push']);
    expect(service.firestore.events, ['claim', 'listen']);
  });

  test('a sync stopped during its push does not pull', () async {
    await startReturningUser();
    final gate = holdNextPush();

    final sync = service.syncNow(force: true);
    await pumpEventQueue();
    await service.stop();
    gate.complete();
    await sync;

    expect(service.calls, ['push']);
  });
}
