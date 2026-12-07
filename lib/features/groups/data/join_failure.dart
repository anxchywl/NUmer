import 'package:cloud_functions/cloud_functions.dart';

// the server refuses public joins past the daily limit
class JoinLimitReached implements Exception {
  const JoinLimitReached();
}

// the server refuses join codes after too many wrong ones
class JoinAttemptsExceeded implements Exception {
  const JoinAttemptsExceeded();
}

class JoinFailed implements Exception {
  const JoinFailed(this.message);

  final String message;

  @override
  String toString() => message;
}

Exception joinFailure(
  FirebaseFunctionsException error, {
  bool privateGroup = false,
}) {
  if (error.code == 'resource-exhausted') {
    return privateGroup
        ? const JoinAttemptsExceeded()
        : const JoinLimitReached();
  }
  return JoinFailed(error.message ?? 'Failed to join group');
}
