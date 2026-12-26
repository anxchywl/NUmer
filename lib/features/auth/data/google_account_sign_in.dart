import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_error_kind.dart';
import 'google_chooser.dart';

mixin GoogleAccountSignIn on ChangeNotifier {
  bool _isBusy = false;

  FirebaseAuth get firebaseAuth;
  GoogleChooser get google;

  bool get isBusy => _isBusy;

  @protected
  void setBusy(bool value) {
    if (_isBusy == value) return;
    _isBusy = value;
    notifyListeners();
  }

  // closing google's page is no error
  Future<AuthErrorKind?> signInWithGoogle() async {
    if (_isBusy) return null;
    setBusy(true);
    try {
      final account = await google.choose();
      if (account == null) return null;
      if (!isUniversityEmail(account.email)) {
        return AuthErrorKind.universityOnly;
      }
      await firebaseAuth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: account.idToken),
      );
      return null;
    } on GoogleSignInException {
      return AuthErrorKind.signInFailed;
    } on FirebaseAuthException catch (error) {
      return authErrorKindFor(error.code);
    } finally {
      setBusy(false);
    }
  }
}
