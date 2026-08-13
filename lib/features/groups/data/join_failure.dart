import 'package:cloud_functions/cloud_functions.dart';

// the server refuses joins past the daily limit
class JoinLimitReached implements Exception {
  const JoinLimitReached();
}

// ended, replaced or never there, the server does not say which
class InviteGone implements Exception {
  const InviteGone();
}

class JoinFailed implements Exception {
  const JoinFailed(this.message);

  final String message;

  @override
  String toString() => message;
}

Exception joinFailure(FirebaseFunctionsException error) =>
    error.code == 'resource-exhausted'
    ? const JoinLimitReached()
    : JoinFailed(error.message ?? 'Failed to join group');

Exception inviteFailure(FirebaseFunctionsException error) =>
    error.code == 'not-found' && error.message == 'This invite no longer works.'
    ? const InviteGone()
    : joinFailure(error);
