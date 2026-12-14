import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/sync/bootstrap_pull.dart';

FirebaseException _error(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

void main() {
  var reconnects = 0;
  Future<void> reconnect() async => reconnects++;
  void current() {}

  setUp(() => reconnects = 0);

  test('an unreachable server is tried again after a reconnect', () async {
    var tries = 0;
    final result = await retryWhileUnreachable(
      () async {
        if (++tries == 1) throw _error('unavailable');
        return 'pulled';
      },
      reconnect: reconnect,
      ensureCurrent: current,
    );

    expect(result, 'pulled');
    expect(reconnects, 1);
  });

  test('a refusal is not tried again', () async {
    var tries = 0;
    await expectLater(
      retryWhileUnreachable<void>(
        () async {
          tries++;
          throw _error('permission-denied');
        },
        reconnect: reconnect,
        ensureCurrent: current,
      ),
      throwsA(isA<FirebaseException>()),
    );
    expect(tries, 1);
    expect(reconnects, 0);
  });

  test('the server stays unreachable past the window', () async {
    await expectLater(
      retryWhileUnreachable<void>(
        () async => throw _error('unavailable'),
        reconnect: reconnect,
        ensureCurrent: current,
        window: const Duration(milliseconds: 100),
      ),
      throwsA(isA<FirebaseException>()),
    );
    expect(reconnects, 0);
  });

  test('a sync that stopped meanwhile does not try again', () async {
    var tries = 0;
    await expectLater(
      retryWhileUnreachable<void>(
        () async {
          tries++;
          throw _error('unavailable');
        },
        reconnect: reconnect,
        ensureCurrent: () => throw StateError('stale'),
      ),
      throwsStateError,
    );
    expect(tries, 1);
    expect(reconnects, 0);
  });
}
