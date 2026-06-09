import 'auth_error_kind.dart';

// the checks a form fails before anything is sent
AuthErrorKind? emailInputError(String email) {
  if (email.isEmpty) return AuthErrorKind.emailRequired;
  if (!email.contains('@')) return AuthErrorKind.invalidEmail;
  return null;
}

AuthErrorKind? signInInputError(String email, String password) =>
    emailInputError(email) ??
    (password.isEmpty ? AuthErrorKind.passwordRequired : null);

AuthErrorKind? registrationInputError(
  String email,
  String displayName,
  String password,
) {
  final emailError = emailInputError(email);
  if (emailError != null) return emailError;
  if (displayName.isEmpty) return AuthErrorKind.displayNameRequired;
  if (password.length < 8) return AuthErrorKind.weakPassword;
  return null;
}
