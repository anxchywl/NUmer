import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/data/recording_firestore.dart';
import 'auth_preparation_fakes.dart';
import 'fake_auth_code_api.dart';

// a first sign-in against a server that is slow to answer, end to end through the real sync
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late FakeAuth auth;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('auth_first_sign_in');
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

  setUp(() => auth = FakeAuth());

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
        connectivity: FakeConnectivity(online: true),
        isSignedIn: () => true,
      );
      final controller = AuthController(
        auth: auth,
        firestore: server,
        codeApi: FakeAuthCodeApi(),
        bootstrapLimit: const Duration(seconds: 5),
      )..attachSyncService(sync);
      auth.users.add(FakeUser(uid));

      await waitUntil(
        () => isReady(controller) || controller.lastPreparationError != null,
      );

      expect(controller.lastPreparationError, isNull);
      expect(isReady(controller), isTrue);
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
        connectivity: FakeConnectivity(online: true),
        isSignedIn: () => true,
      );
      final controller = AuthController(
        auth: auth,
        firestore: server,
        codeApi: FakeAuthCodeApi(),
        bootstrapLimit: const Duration(seconds: 3),
      )..attachSyncService(sync);
      auth.users.add(FakeUser(uid));

      await waitUntil(
        () => isReady(controller) || controller.lastPreparationError != null,
      );

      expect(controller.lastPreparationError, isNull);
      expect(isReady(controller), isTrue);
      expect(server.reconnects, 1);
      expect(LocalDatabase.instance.getCourseById('c1')?.name, 'Math');
      await sync.stop();
    },
  );
}
