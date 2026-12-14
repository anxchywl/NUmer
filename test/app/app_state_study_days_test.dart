import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/habits/habit_storage.dart';
import '../features/home/home_fakes.dart';

const _hour = 3600;

void main() {
  final uid = useHabitStorage();
  final messages = <String>[];
  late DateTime now;
  late LocalHabits habits;
  late Habit time;
  late Habit tick;

  final yesterday = DateTime(2026, 12, 2);
  final today = DateTime(2026, 12, 3);

  setUpAll(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async {
            final arguments = call.arguments;
            final title = arguments is Map ? arguments['title'] : null;
            // a running pomodoro shows its own notification
            if (title is String && title.contains('goal')) messages.add(title);
            return call.method == 'initialize' ? true : null;
          },
        );
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    messages.clear();
    now = today.add(const Duration(hours: 9));
    await Storage.saveCourses([course('math', 'Math')]);
    await Storage.setCourseGoalHours('math', 1);
    await Storage.setProgressView('day');
    habits = LocalHabits();
    Future<Habit> add(HabitType type) async => (await habits.createHabit(
      uid(),
      draft(
        type.name,
        type: type,
        target: type == HabitType.time ? 7200 : 1,
        start: DateTime(2026, 11),
        courses: ['math'],
      ),
    ))!;
    time = await add(HabitType.time);
    tick = await add(HabitType.yesNo);
  });

  Future<AppState> loaded() async {
    final state = AppState(now: () => now)..bindHabitService(habits);
    addTearDown(state.dispose);
    await state.load();
    return state;
  }

  // the habits and the messages are written after the stop
  Future<void> settled() async {
    for (var turn = 0; turn < 20; turn++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  LocalHabitHistory? entry(Habit habit, DateTime day) {
    final date = day.toIso8601String().substring(0, 10);
    final found = LocalDatabase.instance.getHabitHistoryById(
      '${habit.id}_$date',
    );
    return found == null || found.deleted ? null : found;
  }

  Future<void> expectDays(
    AppState state, {
    required int before,
    required int after,
  }) async {
    await settled();
    expect(state.todaySecondsFor('math'), after, reason: 'today');
    for (final (day, seconds) in [(yesterday, before), (today, after)]) {
      final stored = await state.secondsByCourseForDay(day);
      expect(stored['math'] ?? 0, seconds, reason: 'sessions of $day');
      expect(entry(time, day)?.value ?? 0, seconds, reason: 'time on $day');
      expect(entry(time, day)?.manualValue ?? 0, 0, reason: 'typed on $day');
      expect(entry(tick, day) != null, seconds > 0, reason: 'tick on $day');
    }
  }

  DateTime at(DateTime day, int hour, [int minute = 0]) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  Future<void> run(AppState state, String kind, DateTime start) async {
    if (kind == 'timer') {
      state.timerRunning['math'] = true;
      state.timerStart['math'] = start;
      await state.stopTimer('math');
    } else {
      state.stopwatchRunning['math'] = true;
      state.stopwatchStart['math'] = start;
      await state.stopStopwatch('math');
    }
  }

  for (final kind in ['timer', 'stopwatch']) {
    test('a $kind over midnight gives each day its part', () async {
      final state = await loaded();
      now = at(today, 1);
      await run(state, kind, at(yesterday, 22, 30));
      await expectDays(state, before: 3 * _hour ~/ 2, after: _hour);
      expect(state.minutesFor('math'), 150);
      expect(messages, ['Daily goal reached']);
    });

    test('a $kind of yesterday closed today counts for yesterday', () async {
      await Storage.saveActiveSession({
        '${kind == 'timer' ? 'timer' : 'stopwatche'}s': {
          'math': {
            'running': true,
            'start': at(yesterday, 18).toIso8601String(),
          },
        },
      });
      final state = await loaded();
      expect(state.hasAnyActiveSession, isFalse);
      await expectDays(state, before: 3 * _hour, after: 0);
      expect(state.hasStudyToday, isFalse);
      expect(messages, isEmpty);
    });
  }

  Future<AppState> afterPomodoro(DateTime start) async {
    await Storage.saveActiveSession({
      'pomodoros': {
        'math': {
          'running': true,
          'phase': PomodoroPhase.work.name,
          'phaseStart': start.toIso8601String(),
        },
      },
    });
    return loaded();
  }

  test('pomodoro rounds of yesterday closed today', () async {
    final state = await afterPomodoro(at(yesterday, 18));
    await expectDays(state, before: 100 * 60, after: 0);
    expect(messages, isEmpty);
  });

  test('a pomodoro round over midnight is shared by both days', () async {
    // 23:50 to 0:15, then rounds of 0:20, 0:50 and 1:20
    final state = await afterPomodoro(at(yesterday, 23, 50));
    await expectDays(state, before: 10 * 60, after: 90 * 60);
    expect(state.minutesFor('math'), 100);
  });

  test('time added over midnight, then deleted part by part', () async {
    final state = await loaded();
    await state.addManualSession(
      courseId: 'math',
      start: at(yesterday, 23),
      end: at(today, 2),
    );
    await expectDays(state, before: _hour, after: 2 * _hour);

    for (final (day, before) in [(today, _hour), (yesterday, 0)]) {
      final session = LocalDatabase.instance.sessions().singleWhere(
        (s) => DateTime.fromMillisecondsSinceEpoch(s.startUtcMs).day == day.day,
      );
      await state.deleteSession(
        id: session.id,
        courseId: 'math',
        startLocal: DateTime.fromMillisecondsSinceEpoch(session.startUtcMs),
        endLocal: DateTime.fromMillisecondsSinceEpoch(session.endUtcMs),
      );
      await expectDays(state, before: before, after: 0);
    }
    expect(state.minutesFor('math'), 0);
  });

  test('a night cut at midnight leaves no minute behind', () async {
    const half = Duration(seconds: 30);
    for (final first in [today, yesterday]) {
      final state = await loaded();
      final before = state.minutesFor('math');
      await state.addManualSession(
        courseId: 'math',
        start: at(yesterday, 23).add(half),
        end: at(today, 1).add(half),
      );
      expect(state.minutesFor('math') - before, 120);
      final parts = LocalDatabase.instance.sessions().toList()
        ..sort((a, b) => a.startUtcMs.compareTo(b.startUtcMs));
      for (final part in first == today ? parts.reversed : parts) {
        await state.deleteSession(
          id: part.id,
          courseId: 'math',
          startLocal: DateTime.fromMillisecondsSinceEpoch(part.startUtcMs),
          endLocal: DateTime.fromMillisecondsSinceEpoch(part.endUtcMs),
        );
      }
      expect(state.minutesFor('math'), before, reason: '$first first');
      await settled();
    }
  });

  test('time added for yesterday brings no message of today', () async {
    final state = await loaded();
    await state.addManualSession(
      courseId: 'math',
      start: at(today, 7),
      end: at(today, 8),
    );
    await settled();
    expect(messages, ['Daily goal reached']);
    messages.clear();
    SharedPreferences.setMockInitialValues({});
    await state.addManualSession(
      courseId: 'math',
      start: at(yesterday, 7),
      end: at(yesterday, 8),
    );
    await expectDays(state, before: _hour, after: _hour);
    expect(messages, isEmpty);
  });

  test('without a progress bar a reached goal is not told', () async {
    await Storage.setProgressView('off');
    final state = await loaded();
    await state.addManualSession(
      courseId: 'math',
      start: at(today, 7),
      end: at(today, 8),
    );
    await settled();
    expect(messages, isEmpty);
  });

  test('deleting an old session over midnight takes from both days', () async {
    // versions before the split stored it whole
    await Storage.addSession(
      courseId: 'math',
      startLocal: at(yesterday, 23),
      endLocal: at(today, 1),
    );
    final state = await loaded();
    for (final day in [yesterday, today]) {
      await habits.syncTimeHabitsForCourse(uid(), 'math', day);
      await habits.updateHabitProgressFromCourse(
        userId: uid(),
        courseId: 'math',
        date: day,
        deltaSeconds: _hour,
      );
    }
    await expectDays(state, before: _hour, after: _hour);
    final session = LocalDatabase.instance.sessions().single;
    await state.deleteSession(
      id: session.id,
      courseId: 'math',
      startLocal: at(yesterday, 23),
      endLocal: at(today, 1),
    );
    await expectDays(state, before: 0, after: 0);
  });
}
