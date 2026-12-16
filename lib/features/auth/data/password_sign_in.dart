import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'auth_error_kind.dart';
import 'auth_input.dart';

mixin PasswordSignIn on ChangeNotifier {
  bool _isBusy = false;

  FirebaseAuth get firebaseAuth;

  bool get isBusy => _isBusy;

  @protected
  void setBusy(bool value) {
    if (_isBusy == value) return;
    _isBusy = value;
    notifyListeners();
  }

  Future<AuthErrorKind?> register({
    required String email,
    required String displayName,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedDisplayName = displayName.trim();

    final invalid = registrationInputError(
      trimmedEmail,
      trimmedDisplayName,
      password,
    );
    if (invalid != null) return invalid;

    setBusy(true);
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        return AuthErrorKind.accountCreationFailed;
      }

      if (user.displayName != trimmedDisplayName) {
        await user.updateDisplayName(trimmedDisplayName);
      }

      return null;
    } on FirebaseAuthException catch (e) {
      final kind = authErrorKindFor(e.code);
      return kind == AuthErrorKind.signInFailed
          ? AuthErrorKind.accountCreationFailed
          : kind;
    } catch (_) {
      return AuthErrorKind.accountCreationFailed;
    } finally {
      setBusy(false);
    }
  }

  Future<AuthErrorKind?> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final invalid = signInInputError(trimmedEmail, password);
    if (invalid != null) return invalid;

    setBusy(true);
    try {
      await firebaseAuth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return authErrorKindFor(e.code);
    } finally {
      setBusy(false);
    }
  }
}
