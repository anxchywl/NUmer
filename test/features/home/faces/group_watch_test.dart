import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/faces/group/group_face_data.dart';
import 'package:numer_app/features/home/faces/group/group_watch.dart';
import 'package:numer_app/features/home/faces/group/nudge_result.dart';

import 'group_fakes.dart';

final _now = DateTime(2026, 12, 4, 12);

void main() {
  late FakeGroups groups;
  late GroupWatch watch;

  // the clock of the watch follows the one the tester pumps
  void run(String name, Future<void> Function(WidgetTester tester) body) =>
      testWidgets(name, (tester) async {
        final start = tester.binding.clock.now();
        groups = FakeGroups();
        watch =
            GroupWatch(
                groups,
                'me',
                now: () =>
                    _now.add(tester.binding.clock.now().difference(start)),
              )
              ..watchesNudges = true
              ..start();
        await body(tester);
        // a timer that outlived the tile would fail the test
        watch.dispose();
        expect(groups.isWatched, isFalse);
      });

  Future<void> members(WidgetTester tester, List<String>? ids) async {
    groups.memberships.add(
      ids == null ? null : [for (final id in ids) membership(id)],
    );
    await tester.pump();
  }

  Future<void> week(WidgetTester tester) async {
    groups.stats.add(
      statistics([
        member('a', 100),
        member('b', 90),
        member('me', 80),
        member('x', 0),
      ]),
    );
    await tester.pump();
  }

  Future<void> fail(WidgetTester tester) async {
    groups.stats.addError(StateError('denied'));
    await tester.pump();
  }

  run('the next memberships open a failed group again', (tester) async {
    await members(tester, ['g1']);
    await fail(tester);
    expect(watch.data.status, GroupFaceStatus.unavailable);

    await members(tester, ['g1']);
    expect(groups.watched, hasLength(2));
    // still nothing to show, so the failure stands
    expect(watch.data.status, GroupFaceStatus.unavailable);
    await week(tester);
    expect(watch.data.status, GroupFaceStatus.ready);
  });

  run('a failed group is tried again, less often and not forever', (
    tester,
  ) async {
    await members(tester, ['g1']);
    final gaps = <int>[];
    var last = tester.binding.clock.now();
    await fail(tester);
    for (var i = 0; i < 300; i++) {
      final before = groups.watched.length;
      await tester.pump(const Duration(seconds: 1));
      if (groups.watched.length == before) continue;
      gaps.add(tester.binding.clock.now().difference(last).inSeconds);
      last = tester.binding.clock.now();
      await fail(tester);
    }
    expect(gaps, [2, 4, 8, 16, 32]);
  });

  run('failed memberships are listened to again', (tester) async {
    groups.memberships.addError(StateError('unavailable'));
    await tester.pump();
    expect(watch.data.status, GroupFaceStatus.unavailable);
    expect(groups.memberships.hasListener, isFalse);

    await tester.pump(const Duration(seconds: 2));
    await members(tester, ['g1']);
    await week(tester);
    expect(watch.data.status, GroupFaceStatus.ready);
  });

  run('a stopped watch does not try again', (tester) async {
    await members(tester, ['g1']);
    await fail(tester);
    watch.stop();
    await tester.pump(const Duration(minutes: 5));
    expect(groups.watched, hasLength(1));
    expect(groups.isWatched, isFalse);
  });

  run('offline with nothing stored is no claim about groups', (tester) async {
    await members(tester, null);
    expect(watch.data.status, GroupFaceStatus.loading);
    await tester.pump(const Duration(seconds: 5));
    expect(watch.data.status, GroupFaceStatus.unavailable);
    await members(tester, []);
    expect(watch.data.status, GroupFaceStatus.none);
  });

  run('a failed nudge keeps the cooldown the server reported', (tester) async {
    await members(tester, ['g1']);
    await week(tester);
    groups
      ..nudgeError = StateError('Please wait')
      ..nudgeAnswer = Completer();
    NudgeResult? result;
    watch.nudge().then((value) => result = value);
    groups.cooldowns.add(_now.subtract(const Duration(minutes: 20)));
    await tester.pump();
    expect(result, isNull);
    groups.nudgeAnswer!.complete();
    await tester.pump();
    expect(result, NudgeResult.failed);
    expect(watch.nudgeWait, const Duration(minutes: 40));
  });

  run('a cooldown that cannot be read leaves the group alone', (tester) async {
    await members(tester, ['g1']);
    await week(tester);
    groups.cooldowns.addError(StateError('denied'));
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));
    expect(watch.data.status, GroupFaceStatus.ready);
    expect(groups.watched, hasLength(1));
  });

  run('a new day asks for its week and wakes nothing that sleeps', (
    tester,
  ) async {
    await members(tester, ['g1']);
    watch.onNewDay();
    await members(tester, ['g1']);
    expect(groups.watched, hasLength(2));
    watch
      ..stop()
      ..onNewDay();
    expect(groups.isWatched, isFalse);
  });
}
