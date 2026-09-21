import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/launch/launch_timeline.dart';

const _frame = 1 / 60;

double _secondsUntilBorn(LaunchTimeline timeline, {required double readyAt}) {
  var now = 0.0;
  while (!timeline.isBorn) {
    timeline.tick(_frame, ready: now >= readyAt);
    now += _frame;
    if (now > 60) fail('the galaxy is never there');
  }
  return now;
}

void main() {
  test('an app that is ready at once shows home after about 0.85 s', () {
    final timeline = LaunchTimeline(firstRun: false);
    expect(_secondsUntilBorn(timeline, readyAt: 0), closeTo(0.85, 0.05));
  });

  test('a slow launch adds little once it is ready', () {
    for (final readyAt in [0.2, 0.5, 1.0, 3.0, 20.0]) {
      final timeline = LaunchTimeline(firstRun: false);
      final home = _secondsUntilBorn(timeline, readyAt: readyAt);
      expect(home - readyAt, lessThan(0.8), reason: 'ready at $readyAt');
    }
  });

  test('a galaxy that waits keeps turning', () {
    final timeline = LaunchTimeline(firstRun: false);
    var turned = 0.0;
    for (var i = 0; i < 60 * 45; i++) {
      timeline.tick(_frame, ready: false);
      expect(timeline.turned, greaterThan(turned));
      turned = timeline.turned;
    }
    expect(timeline.t, lessThanOrEqualTo(skyBorn));
    expect(turned, closeTo(45, 0.1));
  });

  test('a long frame slows the picture instead of making it jump', () {
    final timeline = LaunchTimeline(firstRun: false)..tick(2, ready: true);
    expect(timeline.t, lessThan(0.2));
  });

  test('the first run takes its time', () {
    final timeline = LaunchTimeline(firstRun: true);
    expect(_secondsUntilBorn(timeline, readyAt: 0), closeTo(2.43, 0.05));
  });

  test('the galaxy drifts on while home comes in', () {
    final timeline = LaunchTimeline(firstRun: false);
    _secondsUntilBorn(timeline, readyAt: 0);
    timeline.part(_frame);
    expect(timeline.t, greaterThan(skyBorn));
  });
}
