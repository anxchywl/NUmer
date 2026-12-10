import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/home/home_fakes.dart';
import '../time_zones/session_storage.dart';

// the live notification of a running session
const _live = 888;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final scheduled = <int, (String, String)>{};
  final shown = <int, (String, String)>{};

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
