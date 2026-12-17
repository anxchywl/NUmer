import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'auth_error_kind.dart';

// codes the token service gives a saved sign-in it will never refresh again
AuthErrorKind? endedSessionReason(String code) => switch (code) {
  'user-disabled' => AuthErrorKind.accountDisabled,
  'user-token-expired' ||
  'invalid-user-token' ||
  'user-not-found' ||
  'invalid-refresh-token' => AuthErrorKind.sessionExpired,
  _ => null,
};

mixin SavedSessionCheck on ChangeNotifier {
  AuthErrorKind? _endedReason;

  User? get currentUser;

  AuthErrorKind? consumeSessionEndedReason() {
    final reason = _endedReason;
    _endedReason = null;
    return reason;
  }

  // a refused saved sign-in would wait forever, so it ends through the caller's full sign-out
  Future<bool> endIfSessionInvalid(Future<void> Function() signOut) async {
    final user = currentUser;
    if (user == null) return false;
    try {
      await user.getIdToken(true);
      return false;
    } on FirebaseAuthException catch (error) {
      final reason = endedSessionReason(error.code);
      if (reason == null || currentUser?.uid != user.uid) return false;
      _endedReason = reason;
      await signOut();
      return true;
    }
  }
}
