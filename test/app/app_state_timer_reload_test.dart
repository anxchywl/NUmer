import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // timers show and cancel a recording notification
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async => call.method == 'initialize' ? true : null,
        );
    directory = await Directory.systemTemp.createTemp('app_state_timers');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
    await Storage.configureForUser('timers');
    await LocalDatabase.instance.putCourse(
      LocalCourse(
        id: 'c1',
        uid: 'timers',
        name: 'Math',
        day: '',
        start: '',
        end: '',
        colorValue: 0,
        updatedAtMs: 1,
      ),
    );
  });

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  test(
    'a remote refresh during a stop does not start the timer again',
    () async {
      final state = AppState();
      await state.load();
      expect(state.startTimer('c1'), isTrue);
      // the start saves without waiting
      await pumpEventQueue();

      final stopping = state.stopTimer(
        'c1',
        forcedEnd: DateTime.now().add(const Duration(minutes: 2)),
      );
      // what a pull finishing in the middle of the stop runs
      await state.load(force: true);
      await stopping;

      expect(state.timerRunning['c1'], isNot(isTrue));
      final saved = await Storage.getActiveSession();
      final timers = (saved?['timers'] as Map?) ?? const {};
      expect((timers['c1'] as Map?)?['running'], isNot(isTrue));
      expect(LocalDatabase.instance.sessions(), hasLength(1));
    },
  );

  test('a remote refresh keeps a running timer as it is in memory', () async {
    final state = AppState();
    await state.load();
    expect(state.startTimer('c1'), isTrue);
    await pumpEventQueue();
    final start = state.timerStart['c1'];
    // not saved yet, as between two saves of a running timer
    state.timerElapsed['c1'] = const Duration(minutes: 5);

    await state.load(force: true);

    expect(state.timerRunning['c1'], isTrue);
    expect(state.timerStart['c1'], start);
    expect(state.timerElapsed['c1'], const Duration(minutes: 5));
    await state.stopTimer('c1');
  });

  // midnight cuts a session in two, so the parts are counted together
  int studied(String kind) => LocalDatabase.instance
      .sessions()
      .where((s) => s.kind == kind)
      .fold(0, (sum, s) => sum + s.seconds);

  // whole seconds, or a cut at midnight would drop the parts of two
  DateTime ago(int minutes) {
    final time = DateTime.now().subtract(Duration(minutes: minutes));
    return DateTime.fromMillisecondsSinceEpoch(
      time.millisecondsSinceEpoch ~/ 1000 * 1000,
    );
  }

  Iterable<LocalSession> startingAt(DateTime start) => LocalDatabase.instance
      .sessions()
      .where((s) => s.startUtcMs == start.toUtc().millisecondsSinceEpoch);

  test('a stop repeated after a kill adds only the time since', () async {
    final state = AppState();
    await state.load();
    final start = ago(30);
    final studiedBefore = studied('timer');
    final before = state.minutesFor('c1');
    // what a start after a kill finds: the saved active session still running
    void running() {
      state.timerRunning['c1'] = true;
      state.timerStart['c1'] = start;
    }

    running();
    await state.stopTimer(
      'c1',
      forcedEnd: start.add(const Duration(minutes: 10)),
    );
    running();
    await state.stopTimer(
      'c1',
      forcedEnd: start.add(const Duration(minutes: 12)),
    );

    expect(startingAt(start), hasLength(1));
    expect(studied('timer') - studiedBefore, 12 * 60);
    expect(state.minutesFor('c1') - before, 12);
  });

  test(
    'a stopwatch stop repeated after a kill adds only the time since',
    () async {
      final state = AppState();
      await state.load();
      // another day than the timer above, two runs cut at one midnight would share a session
      final start = ago(24 * 60 + 40);
      final studiedBefore = studied('stopwatch');
      final before = state.minutesFor('c1');
      void running() {
        state.stopwatchRunning['c1'] = true;
        state.stopwatchStart['c1'] = start;
      }

      running();
      await state.stopStopwatch(
        'c1',
        forcedEnd: start.add(const Duration(minutes: 10)),
      );
      final session = startingAt(start).single..notes = 'kept';
      await session.save();
      running();
      await state.stopStopwatch(
        'c1',
        forcedEnd: start.add(const Duration(minutes: 15)),
      );

      expect(studied('stopwatch') - studiedBefore, 15 * 60);
      expect(startingAt(start).single.notes, 'kept');
      expect(state.minutesFor('c1') - before, 15);
    },
  );

  test('a paused pomodoro saved again after a kill is counted once', () async {
    final state = AppState();
    await state.load();
    final before = state.minutesFor('c1');
    expect(state.startPomodoro('c1'), isTrue);
    // ten minutes of work, then a pause
    state.pomodoroPhaseStart['c1'] = DateTime.now().subtract(
      const Duration(minutes: 10),
    );
    await state.pausePomodoro('c1');
    final paused = (
      start: state.pomodoroPhaseStart['c1'],
      elapsed: state.pomodoroPhaseElapsed['c1'],
    );

    await state.resetPomodoroAndSave('c1');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    // what a start after a kill finds: the paused phase still saved
    state.pomodoroRunning['c1'] = true;
    state.pomodoroPaused['c1'] = true;
    state.pomodoroPhaseStart['c1'] = paused.start;
    state.pomodoroPhaseElapsed['c1'] = paused.elapsed!;
    await state.resetPomodoroAndSave('c1');

    final pomodoros = LocalDatabase.instance.sessions().where(
      (s) => s.kind == 'pomodoro',
    );
    expect(pomodoros, hasLength(1));
    expect(state.minutesFor('c1') - before, 10);
  });

  test(
    'a later session in the same window is not taken for this run',
    () async {
      final state = AppState();
      await state.load();
      final start = DateTime.now().subtract(const Duration(hours: 2));
      // a manual entry inside the run, which is not part of it
      await Storage.addSession(
        courseId: 'c1',
        startLocal: start.add(const Duration(minutes: 20)),
        endLocal: start.add(const Duration(minutes: 50)),
        kind: 'manual',
      );
      final before = state.minutesFor('c1');
      state.timerRunning['c1'] = true;
      state.timerStart['c1'] = start;

      await state.stopTimer(
        'c1',
        forcedEnd: start.add(const Duration(minutes: 60)),
      );

      expect(state.minutesFor('c1') - before, 60);
    },
  );

  test('a paused pomodoro past its phase ends its work at the pause', () async {
    final state = AppState();
    await state.load();
    expect(state.startPomodoro('c1'), isTrue);
    state.pomodoroPhaseStart['c1'] = DateTime.now().subtract(
      PomodoroPhase.work.length + const Duration(minutes: 5),
    );
    await state.pausePomodoro('c1');
    // paused an hour ago, the app was killed and starts now
    final pausedAt = DateTime.now().subtract(const Duration(hours: 1));
    state.pomodoroPhaseStart['c1'] = pausedAt;

    await state.enforceActiveSessionBounds();

    final work = LocalDatabase.instance.sessions().where(
      (s) =>
          s.kind == 'pomodoro' &&
          s.endUtcMs == pausedAt.toUtc().millisecondsSinceEpoch,
    );
    expect(work, hasLength(1));
  });

  test('a restart after a forgotten pomodoro counts four rounds', () async {
    // whole seconds, a session over midnight is stored in two rounded parts
    final start = DateTime.now()
        .copyWith(millisecond: 0, microsecond: 0)
        .subtract(const Duration(hours: 10));
    await Storage.saveActiveSession({
      'pomodoros': {
        'c1': {
          'running': true,
          'phase': PomodoroPhase.work.name,
          'phaseStart': start.toIso8601String(),
        },
      },
    });
    int studied() => LocalDatabase.instance
        .sessions()
        .where((s) => s.kind == 'pomodoro')
        .fold(0, (sum, s) => sum + s.seconds);
    final before = studied();

    final state = AppState();
    await state.load();
    for (var turn = 0; turn < 100 && state.hasAnyActiveSession; turn++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    expect(state.hasAnyActiveSession, isFalse);
    expect(studied() - before, 4 * 25 * 60);
    await pumpEventQueue();
    final saved = await Storage.getActiveSession();
    final pomodoros = (saved?['pomodoros'] as Map?) ?? const {};
    expect((pomodoros['c1'] as Map?)?['running'], isNot(isTrue));
  });
}
