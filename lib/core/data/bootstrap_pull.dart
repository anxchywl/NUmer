import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

const _unreachable = {'unavailable', 'deadline-exceeded'};
const _firstWait = Duration(milliseconds: 500);
const _longestWait = Duration(seconds: 4);

// a first connection slower than the sdk's 10 s leaves it answering unavailable until it reconnects
Future<T> retryWhileUnreachable<T>(
  Future<T> Function() attempt, {
  required Future<void> Function() reconnect,
  required void Function() ensureCurrent,
  Duration window = const Duration(seconds: 15),
}) async {
  final elapsed = Stopwatch()..start();
  var wait = _firstWait;
  while (true) {
    try {
      return await attempt();
    } on FirebaseException catch (error) {
      if (!_unreachable.contains(error.code)) rethrow;
      if (elapsed.elapsed + wait > window) rethrow;
    }
    ensureCurrent();
    await reconnect();
    await Future<void>.delayed(wait);
    ensureCurrent();
    wait = wait * 2 > _longestWait ? _longestWait : wait * 2;
  }
}

// what a relaunch does: drop the connection the sdk gave up on and connect again
Future<void> reconnectFirestore(FirebaseFirestore firestore) async {
  await firestore.disableNetwork();
  await firestore.enableNetwork();
}
