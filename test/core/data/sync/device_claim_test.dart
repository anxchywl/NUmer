import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/sync/device_claim.dart';
import 'package:numer_app/core/data/sync/sync_batches.dart';

FirebaseException _error(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

// each send waits for the answer the test gives it
class _Server {
  final answers = <Completer<void>>[];

  Future<void> write() {
    final answer = Completer<void>();
    answers.add(answer);
    return answer.future;
  }
}

void main() {
  late _Server server;
  late int now;
  late DeviceClaim claim;
  bool current() => true;

  setUp(() {
    server = _Server();
    now = 0;
    claim = DeviceClaim(() => now);
  });

  test('a refused claim is resent only once its retry is answered', () async {
    claim.send(server.write, current);
    server.answers.single.completeError(_error('permission-denied'));
    await claim.answered(server.write, current);
    expect(claim.refusal, isNotNull);

    now += DeviceClaim.firstRetry.inMilliseconds;
    unawaited(claim.answered(server.write, current));
    expect(server.answers, hasLength(2));

    now += DeviceClaim.lastRetry.inMilliseconds;
    unawaited(claim.answered(server.write, current));
    unawaited(claim.answered(server.write, current));
    expect(server.answers, hasLength(2));

    server.answers.last.complete();
    await claim.answered(server.write, current);
    expect(claim.accepted, isTrue);
    expect(claim.refusal, isNull);
    expect(server.answers, hasLength(2));
  });

  test('a claim that failed for another reason is tried again', () async {
    claim.send(server.write, current);
    server.answers.single.completeError(_error('unavailable'));
    await claim.answered(server.write, current);
    expect(claim.refusal, isNull);
    expect(claim.accepted, isFalse);

    await claim.answered(server.write, current);
    expect(server.answers, hasLength(1));

    now += DeviceClaim.firstRetry.inMilliseconds;
    final waiting = claim.answered(server.write, current);
    expect(server.answers, hasLength(2));
    server.answers.last.complete();
    await waiting;
    expect(claim.accepted, isTrue);
  });

  test('an answer to a claim sent before a reset changes nothing', () async {
    claim.send(server.write, current);
    final old = server.answers.single;
    claim.reset();
    claim.send(server.write, current);

    old.complete();
    await pumpEventQueue();
    expect(claim.accepted, isFalse);

    server.answers.last.completeError(_error('permission-denied'));
    await claim.answered(server.write, current);
    expect(claim.refusal, isNotNull);
  });

  test('a late refusal for an account that is gone changes nothing', () async {
    var signedIn = true;
    claim.send(server.write, () => signedIn);
    signedIn = false;
    server.answers.single.completeError(_error('permission-denied'));
    await claim.answered(server.write, () => signedIn);

    expect(claim.refusal, isNull);
    now += DeviceClaim.lastRetry.inMilliseconds;
    await claim.answered(server.write, () => signedIn);
    expect(server.answers, hasLength(1));
  });

  test('an unanswered claim holds up pushes for one wait only', () async {
    claim.send(server.write, current);
    now += syncAckTimeout.inMilliseconds;

    await claim.answered(server.write, current).timeout(Duration.zero);
    expect(server.answers, hasLength(1));
  });
}
