import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/app/shell/notification_prompt.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/sessions/sessions.dart';

mixin ShellHooks on State<AppShell> {
  AppState? _appState;
  AuthController? _authController;
  bool _profileDialogActive = false;
  bool _reflectionSheetActive = false;
  bool _permissionPromptActive = false;
  CampusReminderSetting? _campus;
  NotificationSwitchWatch? _switchWatch;
  bool _missedChange = false;

  // home opens it when its tour is over or there is none
  final tourGate = HomeTourGate();

  bool get isPromptOpen =>
      _profileDialogActive || _reflectionSheetActive || _permissionPromptActive;

  void onPromptClosed();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final appState = context.read<AppState>();
      _appState = appState;
      appState.addListener(_handleAppStateChanged);
      final auth = context.read<AuthController>();
      _authController = auth;
      auth.addListener(_handleAuthChanged);
      _watchNotificationSwitches(appState, auth);
      // a prompt opened under the launch picture could not be seen
      final launch = LaunchScope.read(context);
      if (launch != null) await launch.finished;
      await tourGate.opened;
      if (!mounted) return;
      await _maybeShowProfileDialog(appState);
      if (mounted) await _maybeAskForNotifications();
      if (mounted) {
        await _maybeReopenActivePomodoro();
      }
      if (_missedChange) _handleAppStateChanged();
    });
  }

  @override
  void dispose() {
    _appState?.removeListener(_handleAppStateChanged);
    _authController?.removeListener(_handleAuthChanged);
    _campus?.removeListener(_checkNotificationSwitches);
    super.dispose();
  }

  void _handleAppStateChanged() {
    if (!mounted) return;
    final state = _appState ?? context.read<AppState>();
    _checkNotificationSwitches();
    if (!tourGate.isOpen) {
      _missedChange = true;
      return;
    }
    unawaited(_maybeShowProfileDialog(state));
    unawaited(_maybeShowReflectionSheet(state));
  }

  void _handleAuthChanged() {
    if (!mounted || !tourGate.isOpen) return;
    final state = _appState ?? context.read<AppState>();
    unawaited(_maybeShowProfileDialog(state));
  }

  Future<void> _maybeShowProfileDialog(AppState appState) async {
    if (_profileDialogActive || !mounted) return;
    final auth = context.read<AuthController>();
    if (!auth.isProfileReady) return;
    final profileData = auth.profile;
    if (profileData == null) return;
    final remoteComplete = profileData['profileComplete'] == true;
    final remoteName = (profileData['profileName'] as String?)?.trim() ?? '';
    final remoteMajor = (profileData['major'] as String?)?.trim() ?? '';
    final remoteContact =
        (profileData['profileContact'] as String?)?.trim() ?? '';
    final remoteHasRequired = remoteName.isNotEmpty;
    final remoteIncomplete = !remoteComplete && !remoteHasRequired;
    final localName = appState.profileName?.trim() ?? '';
    final localHasRequired = localName.isNotEmpty;
    if (appState.profileComplete || localHasRequired) return;
    if (!remoteIncomplete) return;
    _profileDialogActive = true;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final rootContext = context;

    try {
      await showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierLabel: 'Profile setup',
        barrierColor: colorScheme.scrim.withAlpha((0.7 * 255).round()),
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (dialogContext, _, _) {
          return ProfileSetupDialog(
            formBuilder: (focus) => ProfileForm(
              focusMode: focus,
              initialName: appState.profileName?.isNotEmpty == true
                  ? appState.profileName!
                  : remoteName,
              initialMajor: appState.major?.isNotEmpty == true
                  ? appState.major
                  : remoteMajor,
              initialContact: appState.profileContact?.isNotEmpty == true
                  ? appState.profileContact
                  : remoteContact,
              initialGoal: appState.profileGoal,
              initialAvatarIndex: appState.profileAvatarIndex,
              primaryButtonLabel: 'Save profile',
              autofocusName: true,
              onSubmit: (data) async {
                final state = rootContext.read<AppState>();
                rootContext.read<AuthController>().updateDisplayName(data.name);
                await state.saveProfile(
                  name: data.name,
                  goal: data.goal,
                  majorText: data.major,
                  contact: data.contact,
                  avatarIndex: data.avatarIndex,
                  avatarColorValue: data.avatarColorValue,
                );

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
            ),
          );
        },
        transitionBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeIn,
          );
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      );
    } finally {
      _profileDialogActive = false;
    }

    if (!mounted) return;
    onPromptClosed();
    final latestState = _appState ?? context.read<AppState>();
    if (!latestState.shouldShowProfilePrompt) {
      unawaited(_maybeReopenActivePomodoro());
    }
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
    final state = _appState;
    if (state != null) unawaited(_maybeShowReflectionSheet(state));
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
    final course = appState.courses.firstWhere(
      (Course c) => c.id == courseId,
      orElse: () => Course(
        id: courseId,
        name: 'Unknown',
        day: '',
        start: '',
        end: '',
        colorValue: 0xFF94A3B8,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // a tapped notification may have opened another screen meanwhile
      if (ModalRoute.of(context)?.isCurrent == false) return;

      showCourseTimeSheet(context, course);
    });
  }

  Future<void> _maybeShowReflectionSheet(AppState state) async {
    if (_reflectionSheetActive || !mounted) return;
    if (state.pendingReflections.isEmpty) return;

    // Gate by Quick Notes setting: if disabled, we clear and skip
    if (!state.quickNotesEnabled) {
      while (state.pendingReflections.isNotEmpty) {
        state.popPendingReflection();
      }
      return;
    }

    // We only show if there is no other modal (profile dialog)
    if (_profileDialogActive || _permissionPromptActive) return;

    if (state.courseSheetOpen && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_maybeShowReflectionSheet(state));
      });
      return;
    }

    _reflectionSheetActive = true;
    final item = state.pendingReflections.first;

    try {
      await showNumerCappedSheet(
        context: context,
        scrolls: true,
        builder: (_) => ReflectionBottomSheet(
          sessionId: item.sessionId,
          durationSeconds: item.duration,
        ),
      );
    } finally {
      // Remove the processed item and reset flag.
      // We check if it's still the same item to be safe, but popPendingReflection blindly removes first.
      // This is consistent with how we consumed it.
      if (state.pendingReflections.isNotEmpty &&
          state.pendingReflections.first == item) {
        state.popPendingReflection();
      } else {
        // It might have been cleared elsewhere? Unlikely if single thread.
        // But let's just pop.
        state.popPendingReflection();
      }

      _reflectionSheetActive = false;
      if (mounted) onPromptClosed();
    }
  }
}
