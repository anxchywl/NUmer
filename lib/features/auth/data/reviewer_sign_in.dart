import 'package:firebase_auth/firebase_auth.dart';

import 'auth_error_kind.dart';
import 'google_account_sign_in.dart';

export 'google_account_sign_in.dart';

// app review cannot pass the checks of google, so a store build may name one test account
mixin ReviewerSignIn on GoogleAccountSignIn {
  String get reviewerEmail => const String.fromEnvironment('REVIEW_EMAIL');

  bool get allowsReviewer => reviewerEmail.isNotEmpty;

  Future<AuthErrorKind?> signInAsReviewer(String email, String password) async {
    if (isBusy) return null;
    if (!allowsReviewer || email.trim().toLowerCase() != reviewerEmail) {
      return AuthErrorKind.signInFailed;
    }
    setBusy(true);
    try {
      await firebaseAuth.signInWithEmailAndPassword(
        email: reviewerEmail,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (error) {
      return authErrorKindFor(error.code);
    } finally {
      setBusy(false);
    }
  }
}
