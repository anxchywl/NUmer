import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/app_theme.dart';
import 'package:numer_app/app/auth_gate.dart';
import 'package:numer_app/app/routes.dart';
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/links/invite_link.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/startup_metrics.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

// top-level app widget, feeds theme, locale and accent colour into materialapp and routes
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> with WidgetsBindingObserver {
  late final AuthController _auth;
  String? _uid;
  bool _sawSignedOut = false;
  bool _hasHinted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // android starts the app on the link itself
    _receive(WidgetsBinding.instance.platformDispatcher.defaultRouteName);
    _auth = context.read<AuthController>()..addListener(_handleAuthChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      StartupMetrics.markFirstFrame();
      _syncActiveSessions();
      context.read<AppState>().loadThemeMode();
      _handleAuthChanged();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _auth.removeListener(_handleAuthChanged);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<AppState>().refreshDay();
      _syncActiveSessions();
      _refreshConfig();
    }
  }

  // links name nothing but invites, the navigator would look for a page of that name
  @override
  Future<bool> didPushRouteInformation(RouteInformation information) async {
    _receive('${information.uri}');
    _hintAtInvite();
    return true;
  }

  void _receive(String link) {
    final token = inviteTokenIn(link);
    if (token == null) return;
    _hasHinted = false;
    InviteInbox.instance.add(token);
  }

  // the invite waits for an account
  void _hintAtInvite() {
    if (_hasHinted || !InviteInbox.instance.hasPending) return;
    if (!_auth.isInitialized || _auth.currentUser != null) return;
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;
    _hasHinted = true;
    showAppMessage(context, AppLocalizations.of(context)!.inviteSignIn);
  }

  void _handleAuthChanged() {
    if (!mounted) return;
    final uid = _auth.currentUser?.uid;
    final previous = _uid;
    if (uid == null && _auth.isInitialized) _sawSignedOut = true;
    if (uid == null) _hintAtInvite();
    if (uid == previous) return;
    // restoring the session at launch is no change, its launch tap must stay
    if (previous != null || _sawSignedOut) NotificationTaps.instance.clear();
    if (previous == null) {
      _refreshConfig();
    } else {
      InviteInbox.instance.clear();
      // a screen opened for one account must not outlive it
      rootNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      // a forced logout skips the sign out flow, its reminders must go too
      unawaited(_clearUpcoming(previous));
    }
    _uid = uid;
    context.read<CrashReporter>().setUser(uid);
  }

  Future<void> _clearUpcoming(String uid) async {
    final reporter = context.read<CrashReporter>();
    try {
      await context.read<UpcomingStore>().clear(uid);
    } on PlatformException catch (error, stack) {
      reporter.recordError(error, stack);
    }
  }

  void _refreshConfig() {
    // deliberately not awaited, startup must not wait for the network
    context.read<AppConfigService>().refresh();
  }

  void _syncActiveSessions() {
    if (!mounted) return;
    final auth = context.read<AuthController>();
    if (auth.currentUser == null || !auth.isSyncReady || auth.isBootstrapping) {
      return;
    }
    final appState = context.read<AppState>();
    unawaited(appState.enforceActiveSessionBounds());
    final syncService = context.read<SyncService>();
    unawaited(syncService.syncNow(full: false));
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, (ThemeMode, Locale?, Color)>(
      selector: (_, state) =>
          (state.effectiveThemeMode, state.locale, state.accentColor),
      builder: (context, data, _) {
        final themeMode = data.$1;
        final locale = data.$2;
        final accentColor = data.$3;

        return MaterialApp(
          navigatorKey: rootNavigatorKey,
          title: 'Numer',
          debugShowCheckedModeBanner: false,
          themeAnimationDuration: const Duration(milliseconds: 300),
          themeAnimationCurve: Curves.easeInOut,
          theme: buildAppTheme(accentColor, Brightness.light),
          darkTheme: buildAppTheme(accentColor, Brightness.dark),
          themeMode: themeMode,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          // a link that started the app is no page either
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: Navigator.defaultRouteName),
              builder: (_) => const AuthGate(),
            ),
          ],
          routes: {
            Navigator.defaultRouteName: (_) => const AuthGate(),
            routeShell: (_) => const AppShell(),
          },
        );
      },
    );
  }
}
