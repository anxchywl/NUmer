import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/auth/data/auth_error_kind.dart';
import 'package:numer_app/features/auth/data/saved_session.dart';

class _User implements User {
  _User(this.refresh);

  final Future<String?> Function() refresh;

  @override
  String get uid => 'u1';

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) => refresh();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Session extends ChangeNotifier with SavedSessionCheck {
  _Session(this.currentUser);

  @override
  User? currentUser;
  var signOuts = 0;

  Future<void> signOut() async {
    signOuts++;
    currentUser = null;
  }
}

Future<String?> Function() _throws(String code) =>
    () => throw FirebaseAuthException(code: code);

void main() {
  test(
    'a refresh token the server refuses signs out with the reason',
    () async {
      final session = _Session(_User(_throws('invalid-user-token')));

      expect(await session.endIfSessionInvalid(session.signOut), isTrue);

      expect(session.signOuts, 1);
      expect(session.consumeSessionEndedReason(), AuthErrorKind.sessionExpired);
      expect(session.consumeSessionEndedReason(), isNull);
    },
  );

  test('a disabled account signs out as disabled', () async {
    final session = _Session(_User(_throws('user-disabled')));

    await session.endIfSessionInvalid(session.signOut);

    expect(session.consumeSessionEndedReason(), AuthErrorKind.accountDisabled);
  });

  test('no connection keeps the saved sign-in', () async {
    final session = _Session(_User(_throws('network-request-failed')));

    expect(await session.endIfSessionInvalid(session.signOut), isFalse);

    expect(session.signOuts, 0);
    expect(session.consumeSessionEndedReason(), isNull);
  });

  test('a valid session stays signed in', () async {
    final session = _Session(_User(() async => 'token'));

    expect(await session.endIfSessionInvalid(session.signOut), isFalse);

    expect(session.signOuts, 0);
  });

  test('ended session codes map to a reason, others to none', () {
    expect(
      endedSessionReason('user-token-expired'),
      AuthErrorKind.sessionExpired,
    );
    expect(endedSessionReason('user-not-found'), AuthErrorKind.sessionExpired);
    expect(endedSessionReason('too-many-requests'), isNull);
    expect(endedSessionReason('internal-error'), isNull);
  });
}
