import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/sync_batches.dart';

// ignore: subtype_of_sealed_class
class _FakeBatch implements WriteBatch {
  _FakeBatch(this.owner) : ack = owner.ack;

  final _FakeFirestore owner;
  final Completer<void> ack;

  @override
  Future<void> commit() {
    owner.commits++;
    return ack.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  final ack = Completer<void>();
  var commits = 0;

  @override
  WriteBatch batch() => _FakeBatch(this);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

LocalGoal _goal() => LocalGoal(id: 'g1', uid: 'u', updatedAtMs: 1);

Future<void> _markPushed(WriteBatch batch, LocalGoal goal) async {
  goal
    ..dirty = false
    ..updatedAtMs = 2;
}

void main() {
  test('a record stays dirty until the server acknowledges it', () async {
    final firestore = _FakeFirestore();
    final goal = _goal();

    final push = pushInBatches(firestore, [goal], _markPushed);
    await pumpEventQueue();
    expect(goal.dirty, isTrue);

    firestore.ack.complete();
    await push;
    expect(goal.dirty, isFalse);
    expect(goal.updatedAtMs, 2);
  });

  test('an edit made during the commit stays dirty', () async {
    final firestore = _FakeFirestore();
    final goal = _goal();

    final push = pushInBatches(firestore, [goal], _markPushed);
    await pumpEventQueue();
    goal.updatedAtMs = 5;
    firestore.ack.complete();
    await push;

    expect(goal.dirty, isTrue);
    expect(goal.updatedAtMs, 5);
  });

  testWidgets('an unanswered commit gives up and leaves the record dirty', (
    tester,
  ) async {
    final goal = _goal();
    Object? error;

    unawaited(
      pushInBatches(_FakeFirestore(), [
        goal,
      ], _markPushed).catchError((Object e) => error = e),
    );
    await tester.pump(syncAckTimeout + const Duration(seconds: 1));

    expect(error, isA<TimeoutException>());
    expect(goal.dirty, isTrue);
  });

  testWidgets('a record waiting for its acknowledgement is not sent again', (
    tester,
  ) async {
    final firestore = _FakeFirestore();
    final unacked = UnackedWrites();
    final waiting = _goal();
    final edited = LocalGoal(id: 'g2', uid: 'u', updatedAtMs: 1);
    final sent = <String>[];
    Future<void> record(WriteBatch batch, LocalGoal goal) async {
      sent.add(goal.id);
      await _markPushed(batch, goal);
    }

    unawaited(
      pushInBatches(
        firestore,
        [waiting],
        record,
        unacked: unacked,
      ).catchError((Object _) {}),
    );
    await tester.pump(syncAckTimeout + const Duration(seconds: 1));
    unawaited(
      pushInBatches(firestore, [waiting, edited], record, unacked: unacked),
    );
    await tester.pump();

    expect(sent, ['g1', 'g2']);
    expect(waiting.dirty, isTrue);

    firestore.ack.complete();
    await tester.pump();
    expect(unacked.isPending(waiting), isFalse);
  });

  test('a push whose account is gone stops before the commit', () async {
    final firestore = _FakeFirestore();
    final goals = [_goal(), LocalGoal(id: 'g2', uid: 'u', updatedAtMs: 1)];
    var written = 0;

    await pushInBatches(
      firestore,
      goals,
      (batch, goal) async => written++,
      isStale: () => written > 0,
    );

    expect(written, 1);
    expect(goals.every((goal) => goal.dirty), isTrue);
  });

  test('the next slice is not sent once the account is gone', () async {
    final firestore = _FakeFirestore()..ack.complete();
    final goals = [
      for (var i = 0; i < 451; i++)
        LocalGoal(id: 'g$i', uid: 'u', updatedAtMs: 1),
    ];
    var written = 0;

    await pushInBatches(
      firestore,
      goals,
      (batch, goal) async => written++,
      isStale: () => firestore.commits > 0,
    );

    expect(written, 450);
    expect(firestore.commits, 1);
  });
}
