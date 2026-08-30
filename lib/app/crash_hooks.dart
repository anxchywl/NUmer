import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'package:numer_app/core/observability/crash_reporter.dart';

// the framework handler that was already installed still runs
void installCrashHooks(CrashReporter reporter) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    reporter.recordError(
      details.exception,
      details.stack ?? StackTrace.empty,
      fatal: true,
    );
    previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.recordError(error, stack, fatal: true);
    return true;
  };
}

// crash reporting is optional, so its failure must not stop the rest of startup
Future<void> startCrashReporting(
  CrashReporter reporter, {
  required bool installHooks,
}) async {
  try {
    await reporter.init();
  } on FirebaseException catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    return;
  }
  if (installHooks) installCrashHooks(reporter);
}
