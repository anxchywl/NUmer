import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/data/recording_firestore.dart';
import 'fake_auth_code_api.dart';

class _FakeUser implements User {
  _FakeUser(this.uid, {this.emailVerified = true});

  @override
  final String uid;

  @override
  final bool emailVerified;

  @override
  String? get displayName => 'Aru';

  @override
  String? get email => 'a@x.test';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuth implements FirebaseAuth {
  final users = StreamController<User?>();

  @override
  Stream<User?> authStateChanges() => users.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  _FakeSnapshot(this._data);

  final Map<String, dynamic> _data;

  @override
  bool get exists => true;

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeDocument implements DocumentReference<Map<String, dynamic>> {
  _FakeDocument(this.owner);

  final _FakeFirestore owner;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      Future.value(_FakeSnapshot({'profileName': 'Aru', 'displayName': 'Aru'}));

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {}

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => owner.profiles.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeQuery implements CollectionReference<Map<String, dynamic>> {
  _FakeQuery(this.owner);

  final _FakeFirestore owner;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _FakeDocument(owner);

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
  Stream<QuerySnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  final profiles =
      StreamController<DocumentSnapshot<Map<String, dynamic>>>.broadcast();

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _FakeQuery(this);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeConnectivity implements Connectivity {
  _FakeConnectivity({required this.online});

  bool online;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    online ? ConnectivityResult.wifi : ConnectivityResult.none,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

// replaces only the remote reads, the first pull fails like a slow first sign-in
class _FlakySyncService extends SyncService {
  _FlakySyncService(FirebaseFirestore firestore, {required bool online})
    : this._with(firestore, _FakeConnectivity(online: online));

  _FlakySyncService._with(FirebaseFirestore firestore, this.connectivity)
    : super(firestore: firestore, connectivity: connectivity);

  final _FakeConnectivity connectivity;

  var pullFails = true;
  Object? startFails;
  SyncStatus? reported;
  final stoppedWhileOpen = <String?>[];

  @override
  Future<void> stop() {
    if (uid != null) stoppedWhileOpen.add(LocalDatabase.instance.currentUid);
    return super.stop();
  }

  @override
  SyncStatus get status => reported ?? super.status;

  void report(SyncStatus value) {
    reported = value;
    notifyListeners();
  }

  @override
  Future<void> start({
    required String uid,
    required String deviceId,
    Future<void> Function()? onForcedLogout,
    bool bootstrap = false,
  }) {
    final failure = startFails;
    if (failure != null) throw failure;
    return super.start(
      uid: uid,
      deviceId: deviceId,
      onForcedLogout: onForcedLogout,
      bootstrap: bootstrap,
    );
  }

  @override
  Future<void> pushDirty() async {}

  @override
  Future<int> pullSince({bool full = false}) async {
    if (pullFails) throw StateError('server unreachable');
    lastPull = DateTime.now();
    return 0;
  }
}

// before the first auth event a controller counts as ready with no user
bool _ready(AuthController controller) =>
    controller.currentUser != null && controller.isSyncReady;

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late _FakeAuth auth;
  late _FakeFirestore firestore;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('auth_preparation');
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
    auth = _FakeAuth();
    firestore = _FakeFirestore();
  });

  AuthController signIn(
    String uid,
    SyncService sync, {
    Duration bootstrapLimit = const Duration(seconds: 15),
  }) {
    final controller = AuthController(
      auth: auth,
      firestore: firestore,
      codeApi: FakeAuthCodeApi(),
      bootstrapLimit: bootstrapLimit,
    )..attachSyncService(sync);
    auth.users.add(_FakeUser(uid));
    return controller;
  }

  Future<void> cacheCompletedProfile(String uid, {String name = 'Aru'}) async {
    await Storage.configureForUser(uid);
    await LocalDatabase.instance.putUser(
      LocalUserDoc(
        id: uid,
        uid: uid,
        updatedAtMs: 1,
        profileName: name,
        profileComplete: true,
        onboardingCompleted: true,
        dirty: false,
      ),
    );
  }

  test('retry after a failed first pull works while still online', () async {
    final sync = _FlakySyncService(firestore, online: true);
    final controller = signIn('first-sign-in', sync);
    await _until(() => controller.lastPreparationError != null);
    expect(controller.preparationFailed, isTrue);

    sync.pullFails = false;
    unawaited(controller.retryPreparation());
    await _until(
      () => controller.isSyncReady || controller.lastPreparationError != null,
    );

    expect(controller.lastPreparationError, isNull);
    expect(controller.isSyncReady, isTrue);
  });

  test('retry recovers a first sign-in that started offline', () async {
    final sync = _FlakySyncService(firestore, online: false)..pullFails = false;
    final controller = signIn(
      'started-offline',
      sync,
      bootstrapLimit: const Duration(milliseconds: 200),
    );
    await _until(() => controller.lastPreparationError != null);
    expect(controller.preparationFailed, isTrue);

    // the network came up without a connectivity event
    sync.connectivity.online = true;
    unawaited(controller.retryPreparation());
    await _until(
      () => controller.isSyncReady || controller.lastPreparationError != null,
    );

    expect(controller.lastPreparationError, isNull);
    expect(controller.isSyncReady, isTrue);
  });

  test(
    'a first sign-in whose claim is never answered is ready with its data',
    () async {
      const uid = 'unanswered-claim';
      final server = RecordingFirestore()
        ..unanswered.add('users/$uid')
        ..pageDelay = const Duration(milliseconds: 400)
        ..docs['users/$uid'] = {'profileName': 'Aru'}
        ..pages['users/$uid/courses'] = [
          RecordedDoc('c1', {
            'name': 'Math',
            'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5),
          }),
        ];
      final sync = SyncService(
        firestore: server,
        connectivity: _FakeConnectivity(online: true),
        isSignedIn: () => true,
      );
      final controller = AuthController(
        auth: auth,
        firestore: server,
        codeApi: FakeAuthCodeApi(),
        bootstrapLimit: const Duration(seconds: 5),
      )..attachSyncService(sync);
      auth.users.add(_FakeUser(uid));

      await _until(
        () => _ready(controller) || controller.lastPreparationError != null,
      );

      expect(controller.lastPreparationError, isNull);
      expect(_ready(controller), isTrue);
      expect(LocalDatabase.instance.getCourseById('c1')?.name, 'Math');
      await sync.stop();
    },
  );

  test(
    'a first sign-in whose first read finds the server unreachable completes',
    () async {
      const uid = 'unreachable-once';
      final server = RecordingFirestore()
        ..docs['users/$uid'] = {'profileName': 'Aru'}
        ..failingGets['users/$uid'] = ['unavailable']
        ..pages['users/$uid/courses'] = [
          RecordedDoc('c1', {
            'name': 'Math',
            'updatedAt': Timestamp.fromMillisecondsSinceEpoch(5),
          }),
        ];
      final sync = SyncService(
        firestore: server,
        connectivity: _FakeConnectivity(online: true),
        isSignedIn: () => true,
      );
      final controller = AuthController(
        auth: auth,
        firestore: server,
        codeApi: FakeAuthCodeApi(),
        bootstrapLimit: const Duration(seconds: 3),
      )..attachSyncService(sync);
      auth.users.add(_FakeUser(uid));

      await _until(
        () => _ready(controller) || controller.lastPreparationError != null,
      );

      expect(controller.lastPreparationError, isNull);
      expect(_ready(controller), isTrue);
      expect(server.reconnects, 1);
      expect(LocalDatabase.instance.getCourseById('c1')?.name, 'Math');
      await sync.stop();
    },
  );

  test('a profile completed offline survives an offline restart', () async {
    await cacheCompletedProfile('offline-restart');
    final controller = signIn(
      'offline-restart',
      _FlakySyncService(firestore, online: false),
    );
    await _until(() => _ready(controller));

    firestore.profiles.add(_FakeSnapshot({}));
    await pumpEventQueue();

    expect(controller.profile?['profileComplete'], isTrue);
  });

  test('a failure with a full cache still lets the user in', () async {
    await cacheCompletedProfile('full-cache');
    final sync = _FlakySyncService(firestore, online: false)
      ..startFails = StateError('sync failed');
    final controller = signIn('full-cache', sync);
    await _until(() => controller.lastPreparationError != null);

    expect(controller.isSyncReady, isTrue);
    expect(controller.preparationFailed, isFalse);
  });

  test('a completed profile without a name is not seeded', () async {
    await cacheCompletedProfile('nameless', name: '');
    final controller = signIn(
      'nameless',
      _FlakySyncService(firestore, online: false),
    );
    await _until(() => _ready(controller));

    firestore.profiles.add(_FakeSnapshot({}));
    await pumpEventQueue();

    expect(controller.profile?['profileComplete'], isNull);
  });

  test('another account never sees the last local profile', () async {
    await cacheCompletedProfile('previous');
    final controller = signIn(
      'previous',
      _FlakySyncService(firestore, online: false),
    );
    await _until(() => _ready(controller));
    controller.applyLocalProfile('Aru');

    auth.users.add(_FakeUser('next', emailVerified: false));
    await pumpEventQueue();

    expect(controller.profile, isNull);
  });

  test('coming online leaves a user with a full cache in the app', () async {
    await cacheCompletedProfile('online-again');
    final sync = _FlakySyncService(firestore, online: false)
      ..startFails = StateError('sync failed');
    final controller = signIn('online-again', sync);
    await _until(() => controller.lastPreparationError != null);

    sync
      ..report(SyncStatus.offline)
      ..report(SyncStatus.upToDate);

    expect(controller.lastPreparationError, isNotNull);
    expect(controller.isSyncReady, isTrue);
  });

  test('a preparation overtaken by another account seeds nothing', () async {
    await cacheCompletedProfile('overtaken');
    final controller = signIn(
      'overtaken',
      _FlakySyncService(firestore, online: false),
    );

    auth.users.add(_FakeUser('verifying', emailVerified: false));
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(controller.profile, isNull);
  });

  test(
    'a direct switch stops the old sync before the next boxes open',
    () async {
      await cacheCompletedProfile('first-account');
      await cacheCompletedProfile('second-account');
      final sync = _FlakySyncService(firestore, online: false);
      final controller = signIn('first-account', sync);
      await _until(() => _ready(controller));

      auth.users.add(_FakeUser('second-account'));
      await _until(() => sync.uid == 'second-account');

      expect(sync.stoppedWhileOpen, ['first-account']);
    },
  );
}
