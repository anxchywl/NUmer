import 'dart:async';

// a broadcast stream whose later listeners start from the last value
Stream<T> replayLast<T extends Object>(Stream<T> source, T? Function() last) =>
    Stream.multi((listener) {
      if (last() case final value?) listener.add(value);
      final subscription = source.listen(
        listener.addSync,
        onError: listener.addErrorSync,
        onDone: listener.closeSync,
      );
      listener.onCancel = subscription.cancel;
    }, isBroadcast: true);
