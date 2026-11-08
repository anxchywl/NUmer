enum AuthErrorKind {
  emailRequired,
  invalidEmail,
  displayNameRequired,
  passwordRequired,
  weakPassword,
  emailInUse,
  wrongCredentials,
  accountDisabled,
  tooManyAttempts,
  offline,
  signInFailed,
  accountCreationFailed,
  notSignedIn,
  emailNotVerified,
  verificationCheckFailed,
  dataDownloadFailed,
  sessionExpired,
}

AuthErrorKind authErrorKindFor(String code) {
  switch (code) {
    case 'email-already-in-use':
      return AuthErrorKind.emailInUse;
    case 'invalid-email':
      return AuthErrorKind.invalidEmail;
    case 'weak-password':
      return AuthErrorKind.weakPassword;
    case 'user-disabled':
      return AuthErrorKind.accountDisabled;
    case 'user-not-found':
    case 'wrong-password':
    // the answer to both while the server hides which addresses exist
    case 'invalid-credential':
    case 'invalid-login-credentials':
      return AuthErrorKind.wrongCredentials;
    case 'too-many-requests':
      return AuthErrorKind.tooManyAttempts;
    case 'network-request-failed':
      return AuthErrorKind.offline;
    default:
      return AuthErrorKind.signInFailed;
  }
}
