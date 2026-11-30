import 'dart:math';

import 'package:cloud_functions/cloud_functions.dart';

const _maximumRetries = 3;
const _firstWait = Duration(seconds: 1);

// many joins at once push each other out, a random and growing wait spreads them
Future<T> retryContended<T>(
  Future<T> Function() join, {
  Future<void> Function(Duration) wait = Future<void>.delayed,
  Random? random,
}) async {
  final chance = random ?? Random();
  for (var retry = 0; ; retry++) {
    try {
      return await join();
    } on FirebaseFunctionsException catch (error) {
      if (error.code != 'aborted' || retry == _maximumRetries) rethrow;
      await wait(_firstWait * ((1 << retry) * (0.5 + chance.nextDouble())));
    }
  }
}
