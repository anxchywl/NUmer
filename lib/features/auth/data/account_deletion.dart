import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'google_chooser.dart';

enum DeleteAccountFailure {
  wrongPassword,
  otherAccount,
  cancelled,
  network,
  failed,
}

DeleteAccountFailure deleteAccountFailureFor(String code) {
  switch (code) {
    case 'wrong-password':
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return DeleteAccountFailure.wrongPassword;
    case 'user-mismatch':
      return DeleteAccountFailure.otherAccount;
    case 'network-request-failed':
      return DeleteAccountFailure.network;
    default:
      return DeleteAccountFailure.failed;
  }
}

// a fresh token carries the new auth_time the server checks for a recent sign-in
Future<DeleteAccountFailure?> reauthenticateForDeletion(
  User user,
  String password,
) async {
  final email = user.email;
  if (email == null) return DeleteAccountFailure.failed;
  return _reauthenticate(
    user,
    EmailAuthProvider.credential(email: email, password: password),
  );
}

Future<DeleteAccountFailure?> reauthenticateWithGoogle(
  User user,
  GoogleChooser google,
) async {
  try {
    final account = await google.choose();
    if (account == null) return DeleteAccountFailure.cancelled;
    final failure = await _reauthenticate(
      user,
      GoogleAuthProvider.credential(idToken: account.idToken),
    );
    // there was no password to get wrong
    return failure == DeleteAccountFailure.wrongPassword
        ? DeleteAccountFailure.failed
        : failure;
  } on GoogleSignInException {
    return DeleteAccountFailure.failed;
  }
}

Future<DeleteAccountFailure?> _reauthenticate(
  User user,
  AuthCredential credential,
) async {
  try {
    await user.reauthenticateWithCredential(credential);
    await user.getIdToken(true);
    return null;
  } on FirebaseAuthException catch (e) {
    return deleteAccountFailureFor(e.code);
  }
}

const _goneCodes = {'user-not-found', 'user-disabled', 'user-token-expired'};

// the default instance is resolved here so a controller can be built without firebase in tests
Future<bool> requestServerDeletion(
  FirebaseFunctions? functions,
  User user,
) async {
  final client = functions ?? FirebaseFunctions.instance;
  try {
    await client.httpsCallable('deleteAccountCallable').call();
    return true;
  } on FirebaseFunctionsException {
    return _isGone(user);
  }
}

// the answer may be lost after the server has already closed the account
Future<bool> _isGone(User user) async {
  try {
    await user.reload();
    return false;
  } on FirebaseAuthException catch (e) {
    return _goneCodes.contains(e.code);
  }
}
