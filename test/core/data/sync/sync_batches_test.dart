import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/sync/sync_batches.dart';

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

Future<void> _write(WriteBatch batch, LocalGoal goal) async {}

void main() {
  // the writer only writes, the answer alone clears the flag
  test('a record stays dirty until the server acknowledges it', () async {
    final firestore = _FakeFirestore();
    final goal = _goal();

    final push = pushInBatches(firestore, [goal], _write);
    await pumpEventQueue();
    expect(goal.dirty, isTrue);

    firestore.ack.complete();
    await push;
    expect(goal.dirty, isFalse);
    expect(goal.updatedAtMs, 1);
  });

  test('an edit made during the commit stays dirty', () async {
    final firestore = _FakeFirestore();
    final goal = _goal();

    final push = pushInBatches(firestore, [goal], _write);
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
      ], _write).catchError((Object e) => error = e),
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
      await _write(batch, goal);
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

  test('a rejected record is set aside and the rest go through', () async {
    final firestore = _RejectingFirestore({'bad'});
    final goals = [
      LocalGoal(id: 'ok1', uid: 'u', updatedAtMs: 1),
      LocalGoal(id: 'bad', uid: 'u', updatedAtMs: 1),
      LocalGoal(id: 'ok2', uid: 'u', updatedAtMs: 1),
    ];
    final rejected = <String>[];

    await pushInBatches(
      firestore,
      goals,
      firestore.write,
      onRejected: (goal, error, _) async =>
          rejected.add('${goal.id} ${error.code}'),
    );

    expect(rejected, ['bad permission-denied']);
    expect([for (final g in goals) g.dirty], [false, true, false]);
    expect(firestore.committed, ['ok1', 'ok2']);
  });

  test('a slice refused whole parks each record', () async {
    final firestore = _RejectingFirestore({'a', 'b'});
    final rejected = <String>[];

    await pushInBatches(
      firestore,
      [
        LocalGoal(id: 'a', uid: 'u', updatedAtMs: 1),
        LocalGoal(id: 'b', uid: 'u', updatedAtMs: 1),
      ],
      firestore.write,
      onRejected: (goal, error, _) async => rejected.add(goal.id),
    );

    expect(rejected, ['a', 'b']);
  });

  test(
    'three refusals with nothing accepted stop as a refused account',
    () async {
      final firestore = _RejectingFirestore({'a', 'b', 'c', 'd'});
      final rejected = <String>[];
      final run = PushRun();

      await expectLater(
        pushInBatches(
          firestore,
          [
            for (final id in ['a', 'b', 'c', 'd'])
              LocalGoal(id: id, uid: 'u', updatedAtMs: 1),
          ],
          firestore.write,
          onRejected: (goal, error, _) async => rejected.add(goal.id),
          run: run,
        ),
        throwsA(isA<SyncAccountRefused>()),
      );
      expect(rejected, isEmpty);
    },
  );

  test(
    'refusals held while nothing went through are parked once one does',
    () async {
      final firestore = _RejectingFirestore({'a', 'b'});
      final rejected = <String>[];
      final run = PushRun();

      await pushInBatches(
        firestore,
        [
          LocalGoal(id: 'a', uid: 'u', updatedAtMs: 1),
          LocalGoal(id: 'b', uid: 'u', updatedAtMs: 1),
          LocalGoal(id: 'ok', uid: 'u', updatedAtMs: 1),
        ],
        firestore.write,
        onRejected: (goal, error, _) async => rejected.add(goal.id),
        run: run,
      );

      expect(rejected, ['a', 'b']);
      expect(firestore.committed, ['ok']);
    },
  );

  test('a refused record is parked with the version that was sent', () async {
    final firestore = _RejectingFirestore({'a', 'b'});
    final goal = LocalGoal(id: 'a', uid: 'u', updatedAtMs: 1);
    final parked = <int>[];
    var writes = 0;

    await pushInBatches(
      firestore,
      [goal, LocalGoal(id: 'b', uid: 'u', updatedAtMs: 1)],
      (batch, item) async {
        await firestore.write(batch, item);
        // an edit made while the single write of a is out, after the whole batch
        if (item.id == 'a' && ++writes == 2) item.updatedAtMs = 2;
      },
      onRejected: (item, error, sent) async {
        if (item.id == 'a') parked.add(sent);
      },
    );

    expect(parked, [1]);
    expect(goal.updatedAtMs, 2);
  });

  test('a record parked before is parked again, not held as a probe', () async {
    final firestore = _RejectingFirestore({'a', 'b', 'c', 'd'});
    final parked = <String>[];

    await pushInBatches(
      firestore,
      [
        for (final id in ['a', 'b', 'c', 'd'])
          LocalGoal(id: id, uid: 'u', updatedAtMs: 1),
      ],
      firestore.write,
      wasParked: (_) => true,
      onRejected: (item, error, _) async => parked.add(item.id),
      run: PushRun(),
    );

    expect(parked, ['a', 'b', 'c', 'd']);
  });

  test('a skipped record is not sent', () async {
    final firestore = _RejectingFirestore({});
    final goals = [
      LocalGoal(id: 'parked', uid: 'u', updatedAtMs: 1),
      LocalGoal(id: 'ok', uid: 'u', updatedAtMs: 1),
    ];

    await pushInBatches(
      firestore,
      goals,
      firestore.write,
      skip: (goal) => goal.id == 'parked',
    );

    expect(firestore.committed, ['ok']);
    expect(goals.first.dirty, isTrue);
  });

  test('without a handler a rejection still fails the push', () async {
    final firestore = _RejectingFirestore({'bad'});

    await expectLater(
      pushInBatches(firestore, [
        LocalGoal(id: 'bad', uid: 'u', updatedAtMs: 1),
      ], firestore.write),
      throwsA(isA<FirebaseException>()),
    );
  });
}

// ignore: subtype_of_sealed_class
class _RejectingBatch implements WriteBatch {
  _RejectingBatch(this.owner);

  final _RejectingFirestore owner;
  final ids = <String>[];

  @override
  Future<void> commit() async {
    if (ids.any(owner.rejects.contains)) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
    owner.committed.addAll(ids);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RejectingFirestore implements FirebaseFirestore {
  _RejectingFirestore(this.rejects);

  final Set<String> rejects;
  final committed = <String>[];

  Future<void> write(WriteBatch batch, LocalGoal goal) async =>
      (batch as _RejectingBatch).ids.add(goal.id);

  @override
  WriteBatch batch() => _RejectingBatch(this);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
