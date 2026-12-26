import 'dart:async';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_google.dart';
import 'push_fakes.dart' show FakeFirestore, FakeMessaging;

class _FakeUser implements User {
  _FakeUser({this.email = 'a@x.test'});

  @override
  final String? email;

  AuthCredential? credential;

  @override
  String? get displayName => 'Aru';

  @override
  String get uid => 'deleting-user';

  @override
  bool get emailVerified => true;

  @override
  List<UserInfo> get providerData => [];

  @override
  Future<UserCredential> reauthenticateWithCredential(
    AuthCredential credential,
  ) async {
    this.credential = credential;
    throw FirebaseAuthException(code: 'invalid-credential');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WillingUser extends _FakeUser {
  @override
  Future<UserCredential> reauthenticateWithCredential(
    AuthCredential credential,
  ) async => _FakeCredential();

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'token';
}

// the server deleted the account and its answer was lost
class _GoneUser extends _WillingUser {
  _GoneUser(this.code);

  final String? code;

  @override
  Future<void> reload() async {
    if (code case final code?) throw FirebaseAuthException(code: code);
  }
}

class _FakeCredential implements UserCredential {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeResult<T> implements HttpsCallableResult<T> {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCallable implements HttpsCallable {
  _FakeCallable(this.failure);

  final FirebaseFunctionsException? failure;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    if (failure case final failure?) throw failure;
    return _FakeResult<T>();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuth implements FirebaseAuth {
  final users = StreamController<User?>();
  int signOuts = 0;

  @override
  Stream<User?> authStateChanges() => users.stream;

  @override
  Future<void> signOut() async => signOuts++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFunctions implements FirebaseFunctions {
  final called = <String>[];
  bool answers = false;
  FirebaseFunctionsException? failure;

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) {
    called.add(name);
    if (answers || failure != null) return _FakeCallable(failure);
    throw UnimplementedError();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('deleteAccountFailureFor', () {
    test('maps every wrong password code', () {
      for (final code in [
        'wrong-password',
        'invalid-credential',
        'invalid-login-credentials',
      ]) {
        expect(
          deleteAccountFailureFor(code),
          DeleteAccountFailure.wrongPassword,
        );
      }
    });

    test('maps a network failure and anything else', () {
      expect(
        deleteAccountFailureFor('user-mismatch'),
        DeleteAccountFailure.otherAccount,
      );
      expect(
        deleteAccountFailureFor('network-request-failed'),
        DeleteAccountFailure.network,
      );
      expect(
        deleteAccountFailureFor('too-many-requests'),
        DeleteAccountFailure.failed,
      );
    });
  });

  group('deleteAccount', () {
    late _FakeAuth auth;
    late _FakeFunctions functions;
    late FakeGoogle google;
    late AuthController controller;

    Future<void> signIn(User user) async {
      auth.users.add(user);
      await pumpEventQueue();
    }

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      auth = _FakeAuth();
      functions = _FakeFunctions();
      google = FakeGoogle();
      controller = AuthController(
        auth: auth,
        firestore: FakeFirestore([]),
        messaging: FakeMessaging([]),
        functions: functions,
        google: google,
      );
    });

    test('a wrong password stops before any preparation or callable', () async {
      final user = _FakeUser();
      await signIn(user);
      var prepared = false;

      final failure = await controller.deleteAccount(
        password: 'wrong',
        beforeDelete: () async => prepared = true,
      );

      expect(failure, DeleteAccountFailure.wrongPassword);
      expect(user.credential, isA<EmailAuthCredential>());
      expect(prepared, isFalse);
      expect(functions.called, isEmpty);
      expect(auth.signOuts, 0);
      expect(controller.currentUser, same(user));
      expect(controller.isBusy, isFalse);
    });

    test('google confirms an account that signed in with it', () async {
      final user = _FakeUser();
      await signIn(user);

      expect(await controller.deleteAccount(), DeleteAccountFailure.failed);
      expect(user.credential, isA<OAuthCredential>());
      expect(functions.called, isEmpty);
    });

    test('closing the page of google deletes nothing', () async {
      final user = _FakeUser();
      google.account = null;
      await signIn(user);

      expect(await controller.deleteAccount(), DeleteAccountFailure.cancelled);
      expect(user.credential, isNull);
      expect(controller.currentUser, same(user));
      expect(controller.isBusy, isFalse);
    });

    test('an account without an email cannot re-authenticate', () async {
      await signIn(_FakeUser(email: null));

      final failure = await controller.deleteAccount(password: 'secret');

      expect(failure, DeleteAccountFailure.failed);
      expect(functions.called, isEmpty);
    });

    Future<Directory> prepareStorage() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('dexterous.com/flutter/local_notifications'),
            (call) async => call.method == 'initialize' ? true : null,
          );
      final directory = await Directory.systemTemp.createTemp('delete_account');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => directory.path,
          );
      return directory;
    }

    test('a deleted account leaves no choices on this device', () async {
      final directory = await prepareStorage();
      SharedPreferences.setMockInitialValues({
        'gpa_target_v1_deleting-user': 3.5,
        'home_layout_v1_deleting-user': '[]',
        'home_layout_v1_someone': '[]',
      });
      functions.answers = true;
      await Storage.configureForUser('deleting-user');
      await signIn(_WillingUser());

      expect(await controller.deleteAccount(password: 'right'), isNull);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {'home_layout_v1_someone'});
      await directory.delete(recursive: true);
    });

    test('an account that is gone counts as deleted', () async {
      final directory = await prepareStorage();
      SharedPreferences.setMockInitialValues({});
      functions.failure = FirebaseFunctionsException(
        code: 'unavailable',
        message: '',
      );
      for (final (code, failure) in [
        (null, DeleteAccountFailure.failed),
        ('network-request-failed', DeleteAccountFailure.failed),
        ('user-not-found', null),
        ('user-disabled', null),
      ]) {
        await Storage.configureForUser('deleting-user');
        await signIn(_GoneUser(code));
        expect(
          await controller.deleteAccount(password: 'right'),
          failure,
          reason: code,
        );
        expect(controller.currentUser, failure == null ? isNull : isNotNull);
      }
      expect(auth.signOuts, 2);
      await directory.delete(recursive: true);
    });
  });
}
