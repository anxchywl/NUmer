import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/home/home_fakes.dart';
import '../time_zones/session_storage.dart';

// the live notification of a running session
const _live = 888;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final scheduled = <int, (String, String)>{};
  final shown = <int, (String, String)>{};
  final times = <int, DateTime>{};

  setUpAll(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async {
            if (call.method == 'initialize') return true;
            if (call.arguments case {'id': final int id}) {
              switch (call.method) {
                case 'zonedSchedule' || 'show':
                  final list = call.method == 'show' ? shown : scheduled;
                  if (call.arguments['scheduledDateTime']
                      case final String at) {
                    times[id] = DateTime.parse(at);
                  }
                  list[id] = (
                    call.arguments['title'] as String,
                    call.arguments['body'] as String,
                  );
                case 'cancel':
                  scheduled.remove(id);
                  shown.remove(id);
              }
            }
            return null;
          },
        );
  });
  useSessionStorage();

  late AppState state;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Storage.saveCourses([course('math', 'Calculus II (MATH 162)')]);
    state = AppState();
    await state.load();
    scheduled.clear();
    shown.clear();
    times.clear();
  });
  tearDown(() => state.dispose());

  Future<void> settled() async {
    for (var turn = 0; turn < 20; turn++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  for (final (language, done, running) in [
    ('en', 'Timer finished', 'Timer - Calculus II (MATH 162)'),
    ('ru', 'Таймер завершён', 'Таймер - Calculus II (MATH 162)'),
    ('kk', 'Таймер аяқталды', 'Таймер - Calculus II (MATH 162)'),
  ]) {
    test('a timer speaks $language', () async {
      await state.setLocale(Locale(language));
      state.startTimer('math');
      await settled();
      expect(scheduled.values.single.$1, done);
      expect(scheduled.values.single.$2, contains('Calculus II'));
      expect(scheduled.values.single.$2, isNot(contains('162')));
      expect(shown[_live]!.$1, running);
      await state.stopTimer('math');
      await settled();
      expect(scheduled, isEmpty);
    });
  }

  List<String> titles() {
    final ids = scheduled.keys.toList()
      ..sort((a, b) => times[a]!.compareTo(times[b]!));
    return [for (final id in ids) scheduled[id]!.$1];
  }

  const work = 'Break is over';
  const pause = 'Time for a break';
  const rounds = [
    pause, work, pause, work, pause, work, //
    'Time for a long break', 'Pomodoro finished',
  ];

  test('a pomodoro tells the end of each phase ahead', () async {
    state.startPomodoro('math');
    await settled();
    expect(titles(), rounds);
    expect(scheduled.values.first.$2, 'Calculus II');
    final first = times.values.reduce((a, b) => a.isBefore(b) ? a : b);
    final last = times.values.reduce((a, b) => a.isAfter(b) ? a : b);
    expect(last.difference(first), const Duration(minutes: 105));

    await state.pausePomodoro('math');
    await settled();
    expect(scheduled, isEmpty);

    await state.resumePomodoro('math');
    await settled();
    expect(titles(), rounds);

    await state.resetPomodoroAndSave('math');
    await settled();
    expect(scheduled, isEmpty);
  });

  test('a start and a pause at once leave nothing behind', () async {
    state.startPomodoro('math');
    await state.pausePomodoro('math');
    await settled();
    expect(scheduled, isEmpty);
    await state.resetPomodoro('math');
  });

  test('a skipped break moves what is left', () async {
    state.startPomodoro('math');
    await settled();
    state.pomodoroPhaseStart['math'] = DateTime.now().subtract(
      const Duration(minutes: 26),
    );
    await state.enforceActiveSessionBounds();
    await settled();
    // passed on by itself, the messages stand as they were
    expect(titles(), rounds);

    await state.skipPomodoroBreak('math');
    await settled();
    expect(titles(), rounds.sublist(2));

    await state.removeCourse('math');
    await settled();
    expect(scheduled, isEmpty);
  });

  test('a pomodoro that ended by itself keeps its last message', () async {
    state.startPomodoro('math');
    await settled();
    state.pomodoroPhaseStart['math'] = DateTime.now().subtract(
      const Duration(hours: 5),
    );
    await state.enforceActiveSessionBounds();
    await settled();
    expect(state.hasAnyActiveSession, isFalse);
    expect(titles().last, 'Pomodoro finished');
  });

  test('a changed language reaches a running session', () async {
    await state.setLocale(const Locale('en'));
    state.startStopwatch('math');
    await settled();
    expect(scheduled.values.single.$1, 'Stopwatch stopped');

    await state.setLocale(const Locale('ru'));
    await settled();
    expect(scheduled.values.single.$1, 'Секундомер остановлен');
    expect(shown[_live]!.$1, startsWith('Секундомер'));
    expect(shown[_live]!.$2, 'Сеанс идёт');
    await state.stopStopwatch('math');
  });
}
