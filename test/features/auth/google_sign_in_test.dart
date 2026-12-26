import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_preparation_fakes.dart';
import 'fake_google.dart';

class _Auth extends FakeAuth {
  final credentials = <AuthCredential>[];
  FirebaseAuthException? failure;
  int signOuts = 0;

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    credentials.add(credential);
    throw failure ?? FirebaseAuthException(code: 'internal-error');
  }

  @override
  Future<void> signOut() async => signOuts++;
}

class _Firestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Auth auth;
  late FakeGoogle google;
  late AuthController controller;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    auth = _Auth();
    google = FakeGoogle();
    controller = AuthController(
      auth: auth,
      firestore: _Firestore(),
      google: google,
    );
  });

  test('only an address of the university itself is let in', () {
    expect(isUniversityEmail('Aru.S@NU.edu.kz '), isTrue);
    for (final email in [
      'aru@gmail.com',
      'aru@notnu.edu.kz',
      'aru@nu.edu.kz.example.com',
      'aru@alumni.nu.edu.kz',
    ]) {
      expect(isUniversityEmail(email), isFalse, reason: email);
    }
  });

  test('another address never reaches the server', () async {
    google.account = (email: 'aru@gmail.com', idToken: 'token');

    expect(await controller.signInWithGoogle(), AuthErrorKind.universityOnly);
    expect(auth.credentials, isEmpty);
    expect(controller.isBusy, isFalse);
  });

  test('the token of google signs in', () async {
    auth.failure = FirebaseAuthException(code: 'network-request-failed');

    expect(await controller.signInWithGoogle(), AuthErrorKind.offline);
    final credential = auth.credentials.single as OAuthCredential;
    expect(credential.idToken, 'token');
    expect(credential.providerId, 'google.com');
    expect(controller.isBusy, isFalse);
  });

  test('closing the page of google says nothing, a failure does', () async {
    google.account = null;
    expect(await controller.signInWithGoogle(), isNull);

    google.failure = const GoogleSignInException(
      code: GoogleSignInExceptionCode.clientConfigurationError,
    );
    expect(await controller.signInWithGoogle(), AuthErrorKind.signInFailed);
    expect(auth.credentials, isEmpty);
  });

  test('a second tap waits for the first', () async {
    final first = controller.signInWithGoogle();
    expect(await controller.signInWithGoogle(), isNull);
    await first;
    expect(google.asked, 1);
  });

  test('an unconfirmed address of an older version signs out', () async {
    auth.users.add(FakeUser('old', emailVerified: false));
    await pumpEventQueue();

    expect(controller.isInitialized, isTrue);
    expect(controller.currentUser, isNull);
    expect(auth.signOuts, 1);
  });
}
