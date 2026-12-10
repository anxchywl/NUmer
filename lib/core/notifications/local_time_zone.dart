import 'dart:async';

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:numer_app/core/observability/crash_reporter.dart';

// sets the zone reminders are scheduled in, a failure keeps the device offset
Future<void> initLocalTimeZone(CrashReporter crash, {Duration? timeout}) async {
  tzdata.initializeTimeZones();
  try {
    final detection = FlutterTimezone.getLocalTimezone();
    final zone = await (timeout == null
        ? detection
        : detection.timeout(timeout));
    tz.setLocalLocation(tz.getLocation(zone.identifier));
  } on Exception catch (error, stack) {
    _useDeviceOffset(crash, error, stack);
  } on ArgumentError catch (error, stack) {
    // the plugin throws this when the platform answers with nothing
    _useDeviceOffset(crash, error, stack);
  }
}

// android and ios both resolve this form as a fixed offset
String fixedOffsetName(Duration offset) {
  final minutes = offset.inMinutes.abs();
  String two(int value) => value.toString().padLeft(2, '0');
  final sign = offset.isNegative ? '-' : '+';
  return 'GMT$sign${two(minutes ~/ 60)}${two(minutes % 60)}';
}

void _useDeviceOffset(CrashReporter crash, Object error, StackTrace stack) {
  crash.recordError(error, stack);
  final offset = DateTime.now().timeZoneOffset;
  final name = fixedOffsetName(offset);
  final zone = tz.TimeZone(offset, isDst: false, abbreviation: name);
  tz.setLocalLocation(tz.Location(name, const [], const [], [zone]));
}
