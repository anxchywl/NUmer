import 'package:numer_app/core/data/sync_service.dart';

class AuthFailure implements Exception {
  final String message;
  AuthFailure(this.message);

  @override
  String toString() => message;
}

// a first sign-in waits for its first pull, not for the push or the device claim after it
Future<void> waitForBootstrapData(
  SyncService? sync, {
  Duration limit = const Duration(seconds: 15),
}) async {
  if (sync == null) return;
  final deadline = DateTime.now().add(limit);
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
