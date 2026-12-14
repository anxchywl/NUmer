import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/sync/sync_batches.dart';

// the claim goes through the same rules and app check as every record, so its answer says
// whether the account may write at all
class DeviceClaim {
  DeviceClaim(this._now);

  static const firstRetry = Duration(minutes: 1);
  static const lastRetry = Duration(minutes: 30);

  final int Function() _now;
  Future<void>? _pending;
  bool _inFlight = false;
  bool _failed = false;
  int _retryAtMs = 0;
  int _answerByMs = 0;
  Duration _backoff = Duration.zero;
  // bumped by reset, so an answer to a claim sent before it changes nothing
  int _epoch = 0;

  bool accepted = false;
  SyncAccountRefused? refusal;

  // current is false once the claim's account is gone, so a late answer changes nothing
  void send(Future<void> Function() write, bool Function() current) {
    _answerByMs = _now() + syncAckTimeout.inMilliseconds;
    _pending = _run(write, current, _epoch);
    unawaited(_pending);
  }

  Future<void> _run(
    Future<void> Function() write,
    bool Function() current,
    int epoch,
  ) async {
    bool stale() => epoch != _epoch || !current();
    _inFlight = true;
    try {
      await write();
      if (stale()) return;
      accepted = true;
      _failed = false;
      refusal = null;
      _backoff = Duration.zero;
    } on FirebaseException catch (error) {
      if (stale()) return;
      _failed = true;
      if (error.code == 'permission-denied') {
        refusal = SyncAccountRefused(error.code);
      }
      final doubled = _backoff * 2;
      _backoff = _backoff == Duration.zero
          ? firstRetry
          : (doubled > lastRetry ? lastRetry : doubled);
      _retryAtMs = _now() + _backoff.inMilliseconds;
    } finally {
      if (epoch == _epoch) _inFlight = false;
    }
  }

  // records go out only once the claim answered, or once it had its time to; a failed claim
  // past its wait is tried again, but never while the one before it is still unanswered
  Future<void> answered(
    Future<void> Function() write,
    bool Function() current,
  ) async {
    if (_failed && !_inFlight && _now() >= _retryAtMs) send(write, current);
    final pending = _pending;
    final left = _answerByMs - _now();
    if (pending == null || left <= 0) return;
    try {
      await pending.timeout(Duration(milliseconds: left));
    } on TimeoutException {
      return;
    }
  }

  void reset() {
    _epoch++;
    _pending = null;
    _inFlight = false;
    _failed = false;
    _retryAtMs = 0;
    _answerByMs = 0;
    _backoff = Duration.zero;
    accepted = false;
    refusal = null;
  }
}
