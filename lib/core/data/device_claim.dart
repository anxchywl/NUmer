import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/sync_batches.dart';

// the claim goes through the same rules and app check as every record, so its answer says
// whether the account may write at all
class DeviceClaim {
  DeviceClaim(this._now);

  static const firstRetry = Duration(minutes: 1);
  static const lastRetry = Duration(minutes: 30);

  final int Function() _now;
  Future<void>? _pending;
  int _retryAtMs = 0;
  Duration _backoff = Duration.zero;

  bool accepted = false;
  SyncAccountRefused? refusal;

  // current is false once the claim's account is gone, so a late answer changes nothing
  void send(Future<void> Function() write, bool Function() current) {
    _pending = _run(write, current);
    unawaited(_pending);
  }

  Future<void> _run(
    Future<void> Function() write,
    bool Function() current,
  ) async {
    try {
      await write();
      if (!current()) return;
      accepted = true;
      refusal = null;
      _backoff = Duration.zero;
    } on FirebaseException catch (error) {
      if (!current() || error.code != 'permission-denied') return;
      refusal = SyncAccountRefused(error.code);
      final doubled = _backoff * 2;
      _backoff = _backoff == Duration.zero
          ? firstRetry
          : (doubled > lastRetry ? lastRetry : doubled);
      _retryAtMs = _now() + _backoff.inMilliseconds;
    }
  }

  // records go out only once the claim answered; a refusal past its wait is tried again
  Future<void> answered(
    Future<void> Function() write,
    bool Function() current,
  ) async {
    if (refusal != null && _now() >= _retryAtMs) send(write, current);
    try {
      await _pending?.timeout(syncAckTimeout);
    } on TimeoutException {
      return;
    }
  }

  void reset() {
    _pending = null;
    _retryAtMs = 0;
    _backoff = Duration.zero;
    accepted = false;
    refusal = null;
  }
}
