import 'dart:math';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/data/join_retry.dart';

class _Highest implements Random {
  @override
  double nextDouble() => 0.5;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late List<Duration> waits;
  late int tries;

  Future<String> join(List<String> failures) {
    waits = [];
    tries = 0;
    return retryContended(
      () async {
        tries++;
        if (failures.isEmpty) return 'g1';
        throw FirebaseFunctionsException(
          code: failures.removeAt(0),
          message: '',
        );
      },
      wait: (time) async => waits.add(time),
      random: _Highest(),
    );
  }

  final refused = throwsA(isA<FirebaseFunctionsException>());

  test('a crowded join is tried again after growing waits', () async {
    expect(await join(['aborted', 'aborted']), 'g1');
    expect(waits, const [Duration(seconds: 1), Duration(seconds: 2)]);
  });

  test('it gives up after three more tries', () async {
    await expectLater(join([for (var i = 0; i < 9; i++) 'aborted']), refused);
    expect(tries, 4);
  });

  test('any other refusal is final', () async {
    for (final code in ['resource-exhausted', 'not-found', 'internal']) {
      await expectLater(join([code]), refused);
      expect(tries, 1, reason: code);
    }
  });
}
