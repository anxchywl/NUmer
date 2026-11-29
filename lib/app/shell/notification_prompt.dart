import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// asked on the first shell after sign-in and terms, with the reason before the system prompt
Future<void> maybeAskForNotifications(
  BuildContext context,
  NotificationPermission permission, {
  CrashReporter? crashReporter,
}) => _reporting(crashReporter, () async {
  if (!await permission.shouldAsk() || !context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  final accepted = await showNumerConfirm(
    context,
    title: l10n.notificationsAskTitle,
    body: l10n.notificationsAskBody,
    confirmLabel: l10n.notificationsAskConfirm,
  );
  if (accepted) {
    await permission.request();
  } else {
    await permission.decline();
  }
});

// a notification switch turned on is the reason itself, so it goes straight to the system
class NotificationSwitchWatch {
  NotificationSwitchWatch(
    this._read,
    this._permission, {
    CrashReporter? crashReporter,
  }) : _crash = crashReporter,
       _last = _read();

  final List<bool> Function() _read;
  final NotificationPermission _permission;
  final CrashReporter? _crash;
  List<bool> _last;

  void check() {
    final now = _read();
    final turnedOn = [
      for (var i = 0; i < now.length; i++) now[i] && !_last[i],
    ].contains(true);
    _last = now;
    if (!turnedOn) return;
    unawaited(_reporting(_crash, _permission.requestIfUndecided));
  }
}

Future<void> _reporting(
  CrashReporter? crash,
  Future<void> Function() action,
) async {
  try {
    await action();
  } on FirebaseException catch (error, stack) {
    crash?.recordError(error, stack);
  } on PlatformException catch (error, stack) {
    crash?.recordError(error, stack);
  }
}
