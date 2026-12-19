import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/launch/launch_timeline.dart';

const _frame = 1 / 60;

double _untilSettled(LaunchTimeline timeline) {
  var now = 0.0;
  while (!timeline.settled) {
    timeline.tick(_frame);
    now += _frame;
    if (now > 3) fail('the tide never settles');
  }
  return now;
}

void main() {
  test('the mark settles at 850 ms, or 2.4 s just after profile setup', () {
    expect(
      _untilSettled(LaunchTimeline(firstRun: false)),
      closeTo(0.85, _frame),
    );
    expect(_untilSettled(LaunchTimeline(firstRun: true)), closeTo(2.4, _frame));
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
