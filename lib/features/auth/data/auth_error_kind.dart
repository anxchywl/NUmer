enum AuthErrorKind {
  universityOnly,
  accountDisabled,
  tooManyAttempts,
  offline,
  signInFailed,
  dataDownloadFailed,
  sessionExpired,
}

AuthErrorKind authErrorKindFor(String code) => switch (code) {
  'user-disabled' => AuthErrorKind.accountDisabled,
  'too-many-requests' => AuthErrorKind.tooManyAttempts,
  'network-request-failed' => AuthErrorKind.offline,
  _ => AuthErrorKind.signInFailed,
};
