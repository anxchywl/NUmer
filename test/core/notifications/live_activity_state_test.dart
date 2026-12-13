import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/recording_notification_service.dart';
import 'package:numer_app/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = lookupAppLocalizations(const Locale('ru'));
  final service = RecordingNotifService.instance;

  setUpAll(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async => call.method == 'initialize' ? true : null,
        );
  });
  tearDown(service.cancel);

  (Object?, Object?, Object?) texts() {
    final state = service.liveActivityState();
    return (state['kind'], state['kindLabel'], state['endedText']);
  }

  test('a timer and a stopwatch bring the text for their end along', () {
    service.showTimer(
      l10n: l10n,
      courseId: 'c',
      courseName: 'Math',
      elapsedReader: () => Duration.zero,
      countsDown: true,
    );
    expect(texts(), ('timer', 'Таймер', 'Таймер завершён'));
    service.showStopwatch(
      l10n: l10n,
      courseId: 'c',
      courseName: 'Math',
      elapsedReader: () => Duration.zero,
    );
    expect(texts(), ('stopwatch', 'Секундомер', 'Секундомер остановлен'));
  });

  test('a pomodoro says what follows its phase', () {
    service.showPomodoro(
      l10n: l10n,
      courseId: 'c',
      courseName: 'Math',
      pomodoroReader: () => (
        phase: 'Работа',
        ended: 'Пора сделать перерыв',
        remaining: const Duration(minutes: 3),
      ),
    );
    expect(texts(), ('pomodoro', 'Помодоро', 'Пора сделать перерыв'));
    expect(service.liveActivityState()['remainingSeconds'], 180);
  });
}
