import 'package:numer_app/core/data/sync_service.dart';

class AuthFailure implements Exception {
  final String message;
  AuthFailure(this.message);

  @override
  String toString() => message;
}

// a first sign-in waits for its first pull, at most 15 s
Future<void> waitForBootstrapData(SyncService? sync) async {
  if (sync == null) return;
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (sync.lastPull == null &&
      !sync.hasPulledUser &&
      sync.lastError == null) {
    if (DateTime.now().isAfter(deadline)) break;
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
  if (sync.lastPull == null && !sync.hasPulledUser) {
    throw AuthFailure(sync.lastError ?? 'bootstrap timed out');
  }
}
