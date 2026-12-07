import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/auth/auth.dart';

import 'fake_auth_code_api.dart';

class _FakeAuth implements FirebaseAuth {
  @override
  Stream<User?> authStateChanges() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a profile saved offline lets the gate go on before sync', () {
    final auth = AuthController(
      auth: _FakeAuth(),
      firestore: _FakeFirestore(),
      codeApi: FakeAuthCodeApi(),
    );

    auth.applyLocalProfile('Aru');

    expect(auth.profile?['profileName'], 'Aru');
    expect(auth.profile?['profileComplete'], isTrue);
  });
}
