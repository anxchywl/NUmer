import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/local_time_zone.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:timezone/timezone.dart' as tz;

class _RecordingCrash extends NoopCrashReporter {
  final errors = <Object>[];

  @override
  void recordError(Object error, StackTrace stack, {bool fatal = false}) =>
      errors.add(error);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_timezone');
  late _RecordingCrash crash;

  void platformAnswers(Future<Object?> Function() answer) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) => answer());
  }

  // the offset in use now, in the zone the notification plugin schedules in
  Duration localOffset() => tz.TZDateTime.now(tz.local).timeZoneOffset;

  setUp(() => crash = _RecordingCrash());

  test('the detected zone becomes the local one', () async {
    platformAnswers(() async => 'Asia/Almaty');

    await initLocalTimeZone(crash);

    expect(tz.local.name, 'Asia/Almaty');
    expect(crash.errors, isEmpty);
  });

  final failures = <String, Future<Object?> Function()>{
    'an unknown zone name': () async => 'Mars/Olympus',
    'a platform error': () async => throw PlatformException(code: 'zone'),
    'no answer': () async => null,
  };
  for (final failure in failures.entries) {
    test('${failure.key} keeps the device offset and is reported', () async {
      platformAnswers(failure.value);

      await initLocalTimeZone(crash);

      expect(localOffset(), DateTime.now().timeZoneOffset);
      expect(crash.errors, hasLength(1));
    });
  }

  test(
    'a detection that hangs gives way to the device offset',
    () async {
      platformAnswers(() => Completer<Object?>().future);

      await initLocalTimeZone(crash, timeout: const Duration(milliseconds: 20));

      expect(localOffset(), DateTime.now().timeZoneOffset);
      expect(crash.errors.single, isA<TimeoutException>());
    },
    timeout: const Timeout(Duration(seconds: 5)),
  );

  test('the fallback zone has a name both platforms accept', () {
    expect(fixedOffsetName(const Duration(hours: 5)), 'GMT+0500');
    expect(fixedOffsetName(-const Duration(hours: 3, minutes: 30)), 'GMT-0330');
    expect(fixedOffsetName(Duration.zero), 'GMT+0000');
  });
}
