import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth_code_api.dart';
import 'push_fakes.dart';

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
  late FakeMessaging messaging;
  late AuthController controller;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('push_token');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  tearDownAll(() async {
    // opens are queued, so this waits for the one a sign-in left running
    await Storage.configureForUser('last');
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    log = [];
    auth = FakeAuth(log);
    firestore = FakeFirestore(log);
    messaging = FakeMessaging(log);
    controller = AuthController(
      auth: auth,
      firestore: firestore,
      messaging: messaging,
      codeApi: FakeAuthCodeApi(),
    );
  });

  Future<void> signIn(String uid) async {
    auth.users.add(FakeUser(uid));
    await _until(() => log.contains('set users/$uid/fcmTokens/phone'));
    await pumpEventQueue();
  }

  test('signing in saves the token without the permission prompt', () async {
    await signIn('quiet');

    expect(log, contains('get push token'));
    expect(log, isNot(contains('request permission')));
  });

  test('sign-out removes the token before the account signs out', () async {
    await signIn('first');

    await controller.signOut();

    final signedOut = log.indexOf('sign out');
    expect(log.indexOf('delete users/first/fcmTokens/phone'), isNot(-1));
    expect(
      log.indexOf('delete users/first/fcmTokens/phone'),
      lessThan(signedOut),
    );
    expect(log.indexOf('delete push token'), isNot(-1));
    expect(log.indexOf('delete push token'), lessThan(signedOut));
  });

  test('a token refreshed after sign-out is not saved', () async {
    await signIn('refresh');
    await controller.signOut();

    messaging.refreshes.add('later');
    await pumpEventQueue();

    expect(log, isNot(contains('set users/refresh/fcmTokens/later')));
  });

  test('a refreshed token is the one removed at sign-out', () async {
    await signIn('rotated');
    messaging.refreshes.add('second');
    await _until(() => log.contains('set users/rotated/fcmTokens/second'));

    await controller.signOut();

    expect(log, contains('delete users/rotated/fcmTokens/second'));
  });

  test(
    'a server that never answers does not hold sign-out',
    () async {
      await signIn('offline');
      firestore.deletesHang = true;
      messaging.deleteHangs = true;

      await controller.signOut();

      expect(log, contains('sign out'));
    },
    timeout: const Timeout(Duration(seconds: 10)),
  );

  test('a failing token removal does not stop sign-out', () async {
    await signIn('failing');
    firestore.deleteFailure = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );
    messaging.deleteFailure = FirebaseException(
      plugin: 'firebase_messaging',
      code: 'unknown',
    );

    await controller.signOut();

    expect(log, contains('sign out'));
  });

  test('an unexpected release error still signs the account out', () async {
    await signIn('broken');
    messaging.deleteFailure = StateError('plugin broke');

    await expectLater(controller.signOut(), throwsStateError);

    expect(log, contains('sign out'));
  });

  test('a failed sign-out does not leave the app signing out', () async {
    await signIn('stuck');
    auth.signOutFailure = FirebaseAuthException(code: 'internal-error');

    await expectLater(
      controller.signOut(),
      throwsA(isA<FirebaseAuthException>()),
    );

    expect(controller.isSigningOut, isFalse);
  });

  test('the next sign-in saves the token again', () async {
    await signIn('returning');
    await controller.signOut();
    log.clear();

    await signIn('returning');

    expect(log, contains('set users/returning/fcmTokens/phone'));
  });

  test('a registration still running at sign-out saves nothing', () async {
    final token = Completer<String>();
    messaging.pendingToken = token;
    auth.users.add(FakeUser('slow'));
    await _until(() => log.contains('get push token'));

    await controller.signOut();
    token.complete('phone');
    await pumpEventQueue();

    expect(log, isNot(contains('set users/slow/fcmTokens/phone')));
  });
}
