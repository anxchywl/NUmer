import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/launch/launch_timeline.dart';

const _frame = 1 / 60;

double _secondsUntilHome(LaunchTimeline timeline, {required double readyAt}) {
  var now = 0.0;
  while (!timeline.revealsHome) {
    timeline.tick(_frame, ready: now >= readyAt);
    now += _frame;
    if (now > 60) fail('home never appears');
  }
  return now;
}

void main() {
  test('an app that is ready at once shows home after about 0.8 s', () {
    final timeline = LaunchTimeline(firstRun: false);
    expect(_secondsUntilHome(timeline, readyAt: 0), closeTo(0.8, 0.05));
  });

  test('ready within the grace never shows a galaxy', () {
    final timeline = LaunchTimeline(firstRun: false);
    for (var i = 0; i < 6; i++) {
      timeline.tick(_frame, ready: false);
    }
    expect(timeline.started, isFalse);
    timeline.tick(_frame, ready: true);
    expect(timeline.t, SkyTime.constellation);
  });

  test('a slow launch adds at most the dive once it is ready', () {
    for (final readyAt in [0.2, 0.5, 1.0, 3.0, 20.0]) {
      final timeline = LaunchTimeline(firstRun: false);
      final home = _secondsUntilHome(timeline, readyAt: readyAt);
      expect(home - readyAt, lessThan(1.6), reason: 'ready at $readyAt');
    }
  });

  test('the galaxy keeps turning and never dives before the app is ready', () {
    final timeline = LaunchTimeline(firstRun: false);
    var turned = -1.0;
    for (var i = 0; i < 60 * 45; i++) {
      timeline.tick(_frame, ready: false);
      if (!timeline.started) continue;
      expect(timeline.turned, greaterThanOrEqualTo(turned));
      turned = timeline.turned;
    }
    expect(timeline.t, lessThan(SkyTime.hold + 0.1));
    expect(turned, greaterThan(60));
  });

  test('a long frame slows the picture but not the grace', () {
    final timeline = LaunchTimeline(firstRun: false)..tick(0.4, ready: false);
    expect(timeline.t, SkyTime.galaxy);
    timeline.tick(2, ready: true);
    expect(timeline.t, lessThan(1.1));
  });

  test('the first run takes its time and waits with the letter drawn', () {
    expect(
      _secondsUntilHome(LaunchTimeline(firstRun: true), readyAt: 0),
      closeTo(SkyTime.homeFirstRun, 0.05),
    );
    final late = LaunchTimeline(firstRun: true);
    for (var i = 0; i < 60 * 10; i++) {
      late.tick(_frame, ready: false);
    }
    expect(late.t, SkyTime.drawn);
  });

  test('a skip jumps ahead, but only once home is there', () {
    final timeline = LaunchTimeline(firstRun: true);
    for (var i = 0; i < 30; i++) {
      timeline.tick(_frame, ready: false);
    }
    timeline
      ..skip()
      ..tick(_frame, ready: false);
    expect(timeline.t, lessThan(1));
    timeline.tick(_frame, ready: true);
    expect(timeline.t, SkyTime.skip);
  });

  test('a normal launch cannot be skipped', () {
    final timeline = LaunchTimeline(firstRun: false)
      ..tick(_frame, ready: true)
      ..skip()
      ..tick(_frame, ready: true);
    expect(timeline.t, lessThan(SkyTime.drawn));
  });
}
