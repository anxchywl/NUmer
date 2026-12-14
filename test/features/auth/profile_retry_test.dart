import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth_code_api.dart';
import 'push_fakes.dart';

// a first pull that never answers, so the preparation stays unfinished
class _HangingSync extends ChangeNotifier implements SyncService {
  var starts = 0;
  var stops = 0;

  @override
  String? uid;

  @override
  bool get hasPulledUser => false;

  @override
  Future<void> start({
    required String uid,
    required String deviceId,
    Future<void> Function()? onForcedLogout,
    bool bootstrap = false,
  }) {
    starts++;
    this.uid = uid;
    return Completer<void>().future;
  }

  @override
  Future<void> stop() async {
    stops++;
    uid = null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late List<String> log;
  late FakeAuth auth;
  late FakeFirestore firestore;
  late _HangingSync sync;
  late AuthController controller;
  late StreamController<DocumentSnapshot<Map<String, dynamic>>> profile;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('profile_retry');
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

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    log = [];
    auth = FakeAuth(log);
    firestore = FakeFirestore(log);
    profile = firestore.documentStreams['users/u1'] = StreamController();
    sync = _HangingSync();
    controller = AuthController(
      auth: auth,
      firestore: firestore,
      messaging: FakeMessaging(log),
      codeApi: FakeAuthCodeApi(),
    )..attachSyncService(sync);
    auth.users.add(FakeUser('u1'));
    await _until(() => sync.starts == 1);
  });

  int listens() => log.where((entry) => entry == 'listen users/u1').length;

  test('a refused listener keeps the profile it already had', () async {
    profile.add(FakeSnapshot({'profileName': 'Aru', 'profileComplete': true}));
    await pumpEventQueue();

    profile.addError(
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    );
    await pumpEventQueue();

    expect(controller.profileFailed, isTrue);
    expect(controller.isProfileReady, isTrue);
    expect(controller.profile?['profileName'], 'Aru');
  });

  test('retry listens again and restarts an unfinished preparation', () async {
    profile.addError(
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    );
    await pumpEventQueue();
    expect(controller.profileFailed, isTrue);
    expect(controller.profile, isNull);
    expect(listens(), 1);

    final again = firestore.documentStreams['users/u1'] = StreamController();
    await controller.retryLoading();
    await _until(() => sync.starts == 2);

    expect(listens(), 2);
    expect(controller.profileFailed, isFalse);
    expect(sync.stops, 1);
    expect(sync.starts, 2);

    again.add(FakeSnapshot({'profileName': 'Aru'}));
    await pumpEventQueue();
    expect(controller.profile?['profileName'], 'Aru');
  });
}
