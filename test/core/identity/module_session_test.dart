import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/identity/id_token_provider.dart';
import 'package:numer_app/core/identity/module_session.dart';

class _Tokens {
  _Tokens(this.next);

  Future<String> Function() next;
  int calls = 0;
  int refreshes = 0;

  Future<String> call({bool forceRefresh = false}) {
    calls++;
    if (forceRefresh) refreshes++;
    return next();
  }
}

void main() {
  late int signOuts;
  late String? uid;
  ModuleSession session(_Tokens tokens) => ModuleSession(
    idToken: tokens.call,
    currentUid: () => uid,
    signOut: () async => signOuts++,
  );

  setUp(() {
    signOuts = 0;
    uid = 'a';
  });

  test('only the signed in account is current', () {
    final bound = session(_Tokens(() async => 'x'));

    expect(bound.isCurrent('a'), isTrue);
    expect(bound.isCurrent('b'), isFalse);

    uid = 'b';
    expect(bound.isCurrent('a'), isFalse);
    expect(bound.isCurrent('b'), isTrue);

    uid = null;
    expect(bound.isCurrent('b'), isFalse);
  });

  group('a token bound to an account', () {
    final switched = throwsA(isA<SignedOutException>());

    test('is given while that account is signed in', () async {
      final tokens = _Tokens(() async => 'token-a');
      final idToken = session(tokens).idTokenFor('a');

      expect(await idToken(), 'token-a');
      expect(await idToken(forceRefresh: true), 'token-a');
      expect(tokens.refreshes, 1);
    });

    test('is never asked for once another account is signed in', () async {
      final tokens = _Tokens(() async => 'token-b');
      final idToken = session(tokens).idTokenFor('a');

      uid = 'b';

      await expectLater(idToken(), switched);
      expect(tokens.calls, 0);
    });

    test('is refused after sign out', () async {
      final idToken = session(_Tokens(() async => 'x')).idTokenFor('a');

      uid = null;

      await expectLater(idToken(), switched);
    });

    test('is dropped when the account changes while it is fetched', () async {
      final gate = Completer<String>();
      final request = session(_Tokens(() => gate.future)).idTokenFor('a')();

      uid = 'b';
      gate.complete('token');

      await expectLater(request, switched);
    });
  });

  group('renewing', () {
    test('a successful refresh asks for a retry', () async {
      final tokens = _Tokens(() async => 'fresh');

      expect(await session(tokens).renewFor('a'), isTrue);
      expect(tokens.refreshes, 1);
      expect(signOuts, 0);
    });

    test('an expired token signs out once', () async {
      final tokens = _Tokens(
        () => throw FirebaseAuthException(code: 'user-token-expired'),
      );

      expect(await session(tokens).renewFor('a'), isFalse);
      expect(signOuts, 1);
    });

    test('a network or rate limit failure keeps the account', () async {
      for (final code in ['network-request-failed', 'too-many-requests']) {
        final tokens = _Tokens(() => throw FirebaseAuthException(code: code));

        expect(await session(tokens).renewFor('a'), isFalse);
      }
      expect(signOuts, 0);
    });

    test('a signed out user signs out once', () async {
      final tokens = _Tokens(() => throw const SignedOutException());

      expect(await session(tokens).renewFor('a'), isFalse);
      expect(signOuts, 1);
    });

    test('a stale account neither refreshes nor signs out', () async {
      final tokens = _Tokens(() => throw const SignedOutException());
      final subject = session(tokens);

      uid = 'b';

      expect(await subject.renewFor('a'), isFalse);
      expect(tokens.calls, 0);
      expect(signOuts, 0);
    });

    test('an account change during the refresh stops the retry', () async {
      final gate = Completer<String>();
      final renewal = session(_Tokens(() => gate.future)).renewFor('a');

      uid = 'b';
      gate.complete('fresh');

      expect(await renewal, isFalse);
    });

    test('concurrent calls share one refresh', () async {
      final gate = Completer<String>();
      final tokens = _Tokens(() => gate.future);
      final subject = session(tokens);

      final first = subject.renewFor('a');
      final second = subject.renewFor('a');
      gate.complete('fresh');

      expect(await Future.wait([first, second]), [true, true]);
      expect(tokens.refreshes, 1);
    });

    test('a call after the first completed refreshes again', () async {
      final tokens = _Tokens(() async => 'fresh');
      final subject = session(tokens);

      await subject.renewFor('a');
      await subject.renewFor('a');

      expect(tokens.refreshes, 2);
    });
  });
}
