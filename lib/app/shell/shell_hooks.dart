import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/app/shell/notification_prompt.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/data/user_language.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/features/account/account.dart' show StreakFlight;
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/sessions/sessions.dart';

mixin ShellHooks on State<AppShell> {
  AppState? _appState;
  bool _permissionPromptActive = false;
  CampusReminderSetting? _campus;
  NotificationSwitchWatch? _switchWatch;

  bool isInviteOpen = false;

  // the shell opens it when the tour is over or there is none
  final tourGate = HomeTourGate();

  // the prompts wait until the streak has landed
  final streakFlight = StreakFlight();

  bool get isPromptOpen => _permissionPromptActive;

  void onPromptClosed();

  // the prompts of the start have been asked
  bool isSettled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final appState = context.read<AppState>();
      _appState = appState;
      appState.addListener(_checkNotificationSwitches);
      _watchNotificationSwitches(appState, context.read<AuthController>());
      // a prompt opened under the launch picture could not be seen
      final launch = LaunchScope.read(context);
      if (launch != null) await launch.finished;
      await tourGate.opened;
      await WidgetsBinding.instance.endOfFrame;
      await streakFlight.landed;
      if (!mounted) return;
      await _maybeAskForNotifications();
      if (mounted) {
        await _maybeReopenActivePomodoro();
      }
      if (!mounted) return;
      isSettled = true;
      onPromptClosed();
    });
  }

  // the shell is only built once the chosen language is loaded
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.read<AuthController>().currentUser?.uid;
    if (uid == null) return;
    final language = Localizations.localeOf(context).languageCode;
    unawaited(_shareLanguage(uid, language));
    final campus = context.read<CampusReminderSetting?>();
    if (campus != null) unawaited(campus.speak(uid, language));
  }

  Future<void> _shareLanguage(String uid, String language) async {
    final sync = context.read<SyncService?>();
    if (await saveUserLanguage(uid, language)) await sync?.pushNow();
  }

  @override
  void dispose() {
    _appState?.removeListener(_checkNotificationSwitches);
    _campus?.removeListener(_checkNotificationSwitches);
    tourGate.dispose();
    super.dispose();
  }

  // never before sign-in: the shell exists only for an account past the terms
  Future<void> _maybeAskForNotifications() async {
    final permission = context.read<NotificationPermission?>();
    if (permission == null || isPromptOpen) return;
    _permissionPromptActive = true;
    try {
      await maybeAskForNotifications(
        context,
        permission,
        crashReporter: context.read<CrashReporter?>(),
      );
    } finally {
      _permissionPromptActive = false;
    }
    if (!mounted) return;
    onPromptClosed();
  }

  void _watchNotificationSwitches(AppState state, AuthController auth) {
    final permission = context.read<NotificationPermission?>();
    if (permission == null) return;
    final campus = _campus = context.read<CampusReminderSetting?>();
    _switchWatch = NotificationSwitchWatch(
      () {
        final uid = auth.currentUser?.uid;
        return [
          state.sessionNotificationsEnabled,
          state.allowNudges,
          uid != null && (campus?.isOn(uid) ?? false),
        ];
      },
      permission,
      crashReporter: context.read<CrashReporter?>(),
    );
    campus?.addListener(_checkNotificationSwitches);
  }

  void _checkNotificationSwitches() => _switchWatch?.check();

  Future<void> _maybeReopenActivePomodoro() async {
    if (!mounted) return;
    final appState = context.read<AppState>();

    if (appState.activeSessionKind != 'pomodoro') return;
    final courseId = appState.activeSessionCourseId;
    if (courseId == null) return;
    final course = courseOfSession(appState, courseId);
    if (course == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // a tapped notification may have opened another screen meanwhile
      if (ModalRoute.of(context)?.isCurrent == false) return;

      widget.openCourse(context, course);
    });
  }
}
