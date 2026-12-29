import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/launch/launch_timeline.dart';

const _frame = 1 / 60;

double _untilSettled(LaunchTimeline timeline, {bool isReady = false}) {
  var now = 0.0;
  while (!timeline.settled) {
    timeline.tick(_frame, isReady: isReady);
    now += _frame;
    if (now > 3) fail('the tide never settles');
  }
  return now;
}

void main() {
  test('the mark settles at 1.1 s, or 2.4 s just after profile setup', () {
    expect(
      _untilSettled(LaunchTimeline(firstRun: false)),
      closeTo(0.85 * 1.3, 2 * _frame),
    );
    expect(_untilSettled(LaunchTimeline(firstRun: true)), closeTo(2.4, _frame));
  });

  test('the pace follows the wait of the last launches within its limits', () {
    double rise(double wait) =>
        _untilSettled(LaunchTimeline(firstRun: false, expectedWait: wait));
    expect(rise(0.1), closeTo(0.7, 2 * _frame));
    expect(rise(1.2), closeTo(1.56, 2 * _frame));
    expect(rise(9), closeTo(2.4, 2 * _frame));
  });

  test('a page that is ready early speeds the rise up without a jump', () {
    final timeline = LaunchTimeline(firstRun: false, expectedWait: 1.6);
    var last = 0.0;
    var step = 0.0;
    var now = 0.0;
    while (!timeline.settled) {
      timeline.tick(_frame, isReady: now > 0.2);
      final next = timeline.t - last;
      if (!timeline.settled && step > 0) expect(next / step, lessThan(1.3));
      step = next;
      last = timeline.t;
      now += _frame;
    }
    expect(now, inInclusiveRange(0.8, 1.1));
    expect(
      _untilSettled(LaunchTimeline(firstRun: false), isReady: true),
      inInclusiveRange(0.7, 0.85),
    );
  });

  test('waiting starts at rest and loops without a seam', () {
    final timeline = LaunchTimeline(firstRun: false);
    _untilSettled(timeline);
    expect(timeline.breath, 0);
    for (var loop = 0; loop < 15; loop++) {
      for (var frame = 1; frame <= 180; frame++) {
        final previous = timeline.breath;
        timeline.tick(_frame);
        expect(timeline.t, homeAt);
        expect((timeline.breath - previous).abs(), lessThan(0.018));
        if (frame == 90) expect(timeline.breath, closeTo(1, 1e-9));
      }
      expect(timeline.breath, closeTo(0, 1e-9));
    }
  });

  test('a long frame slows the picture instead of making it jump', () {
    final timeline = LaunchTimeline(firstRun: false)..tick(2);
    expect(timeline.t, lessThan(0.2));
  });
}
