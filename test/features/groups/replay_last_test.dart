import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/data/replay_last.dart';

void main() {
  test('a later listener starts from the last value and both follow', () async {
    int? last;
    var cancelled = 0;
    final source = StreamController<int>.broadcast(onCancel: () => cancelled++);
    final shared = replayLast(source.stream, () => last);
    void send(int value) => source.add(last = value);

    final first = <int>[];
    final second = <int>[];
    final one = shared.listen(first.add);
    await pumpEventQueue();
    send(1);
    await pumpEventQueue();
    final two = shared.listen(second.add);
    await pumpEventQueue();
    send(2);
    await pumpEventQueue();
    expect(first, [1, 2]);
    expect(second, [1, 2]);

    await one.cancel();
    expect(cancelled, 0);
    await two.cancel();
    expect(cancelled, 1);
  });

  test('an error and the end reach every listener', () async {
    final source = StreamController<int>.broadcast();
    final shared = replayLast(source.stream, () => null);
    final events = <Object>[];
    shared.listen(
      events.add,
      onError: events.add,
      onDone: () => events.add('done'),
    );
    source.addError('failed');
    await source.close();
    await pumpEventQueue();
    expect(events, ['failed', 'done']);
  });
}
