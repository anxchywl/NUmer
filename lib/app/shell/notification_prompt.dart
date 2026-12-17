import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// asked once on the first shell after sign-in and terms, with the reason before the system prompt
Future<void> maybeAskForNotifications(
  BuildContext context,
  NotificationPermission permission, {
  CrashReporter? crashReporter,
}) async {
  try {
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
      await permission.markAsked();
    }
  } on FirebaseException catch (error, stack) {
    crashReporter?.recordError(error, stack);
  } on PlatformException catch (error, stack) {
    crashReporter?.recordError(error, stack);
  }
}
