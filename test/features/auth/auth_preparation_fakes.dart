import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:numer_app/features/auth/auth.dart';

class FakeUser implements User {
  FakeUser(this.uid, {this.emailVerified = true});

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

class FakeAuth implements FirebaseAuth {
  final users = StreamController<User?>();

  @override
  Stream<User?> authStateChanges() => users.stream;

  @override
  Future<void> signOut() async => users.add(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeConnectivity implements Connectivity {
  FakeConnectivity({required this.online});

  bool online;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    online ? ConnectivityResult.wifi : ConnectivityResult.none,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

// before the first auth event a controller counts as ready with no user
bool isReady(AuthController controller) =>
    controller.currentUser != null && controller.isSyncReady;

Future<void> waitUntil(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}
