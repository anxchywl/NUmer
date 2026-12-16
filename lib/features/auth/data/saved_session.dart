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
  Future<void> signOut();

  AuthErrorKind? consumeSessionEndedReason() {
    final reason = _endedReason;
    _endedReason = null;
    return reason;
  }

  // a saved sign-in the server refuses would wait on data forever, so it signs out instead
  Future<bool> endIfSessionInvalid() async {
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
