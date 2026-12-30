import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/launch/launch_controller.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/app/loading_guard.dart';
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/app/shell/opened_day_tracker.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/app/update_required_screen.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/terms/terms.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/app/launch/loading_screen.dart';

// picks which screen to show based on auth and profile state
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // the account whose profile setup was on screen in this run
  String? _settingUpUid;

  Widget _buildLoader(
    BuildContext context, {
    String? message,
    bool startsIntro = false,
  }) {
    final loader = LoadingScreen(
      message:
          message ??
          AppLocalizations.of(context)?.loadingProfile ??
          'Loading your profile',
      quiet:
          startsIntro ||
          message == null && LaunchScope.stageOf(context).hidesPage,
    );
    final view = message == null ? LaunchView.loading : LaunchView.screen;
    return LaunchMarker(key: ValueKey(view), view: view, child: loader);
  }

  // the key keeps the fade between two different screens
  Widget _screen(Widget child) => LaunchMarker(
    key: ValueKey(child.runtimeType),
    view: LaunchView.screen,
    child: child,
  );

  Widget _guardedLoader(
    BuildContext context,
    AuthController auth, {
    Future<void> Function()? onRetry,
  }) {
    final retry = onRetry ?? auth.retryLoading;
    return LoadingGuard(
      loader: _buildLoader(context),
      failed: auth.profileFailed && auth.profile == null,
      onSlow: () => unawaited(_endIfSessionInvalid(auth)),
      onRetry: () async {
        if (await _endIfSessionInvalid(auth)) return;
        await retry();
      },
      onSignOut: () => unawaited(signOutAndReset(context)),
    );
  }

  // the same sign-out as settings, so a running session is saved and upcoming items cleared
  Future<bool> _endIfSessionInvalid(AuthController auth) =>
      auth.endIfSessionInvalid(() => signOutAndReset(context));

  @override
  Widget build(BuildContext context) {
    return Consumer2<AppConfigService, AuthController>(
      builder: (context, config, auth, _) {
        final child = config.updateRequired
            ? _screen(
                UpdateRequiredScreen(
                  onRecheck: () => config.refresh(force: true),
                ),
              )
            : _buildForAuthState(context, auth);
        // nobody sees a fade under the launch picture
        final hidden = LaunchScope.stageOf(context).hidesPage;
        // two half-faded screens would let the black window through
        return ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: hidden ? 0 : 180),
            // a screen keeps the times it was built with, also one built under the picture
            reverseDuration: const Duration(milliseconds: 180),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildForAuthState(BuildContext context, AuthController auth) {
    if (!auth.isInitialized) {
      return _buildLoader(context);
    }

    if (auth.wasForcedLoggedOut) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showAppMessage(
          context,
          AppLocalizations.of(context)!.authSignedOutElsewhere,
          isError: true,
        );
        auth.clearForcedLogoutFlag();
      });
    }

    if (auth.currentUser == null) {
      final ended = auth.consumeSessionEndedReason();
      if (ended != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showAuthError(context, ended);
        });
      }
      if (auth.consumeAccountDeletedMessage()) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showAppMessage(context, AppLocalizations.of(context)!.accountDeleted);
        });
      }
      final appState = context.read<AppState>();
      if (appState.isLoaded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.read<AppState>().unload();
        });
      }
      return _screen(const AuthScreen());
    }

    // a failed preparation never becomes ready, so its error comes before the loader
    if (auth.preparationFailed) {
      return _screen(
        LoadFailedView(
          message: authErrorText(
            AppLocalizations.of(context)!,
            auth.lastPreparationError!,
          ),
          onRetry: () => unawaited(auth.retryPreparation()),
          onSignOut: () => unawaited(signOutAndReset(context)),
        ),
      );
    }

    if (auth.isBootstrapping || !auth.isSyncReady || !auth.isProfileReady) {
      if (auth.isSigningOut) {
        return _buildLoader(
          context,
          message:
              AppLocalizations.of(context)?.loggingOut ??
              'Logging out of account...',
        );
      }
      return _guardedLoader(context, auth);
    }

    final profileData = auth.profile;
    final uid = auth.currentUser!.uid;
    if (profileData == null) {
      return _guardedLoader(context, auth);
    }

    final settingUp = !_isSetUp(profileData);
    return LaunchMarker(
      key: ValueKey(uid),
      // past the terms the pages inside say what they are
      view: settingUp || hasAcceptedTerms(uid, profileData)
          ? null
          : LaunchView.screen,
      child: TermsGate(
        uid: uid,
        profile: profileData,
        isSettingUp: settingUp,
        onAccepted: () => unawaited(context.read<SyncService>().pushNow()),
        onSignOut: () => unawaited(signOutAndReset(context)),
        child: _buildForProfile(context, auth, profileData),
      ),
    );
  }

  String _nameIn(Map<String, dynamic> profile) =>
      (profile['profileName'] as String?)?.trim() ??
      (profile['displayName'] as String?)?.trim() ??
      '';

  // accounts of 1.0.3 have a name and no finished setup, only the mark sends one there
  bool _isSetUp(Map<String, dynamic> profile) =>
      profile['onboardingCompleted'] == true ||
      profile['profileComplete'] == true ||
      (_nameIn(profile).isNotEmpty && profile['setupPending'] != true);

  // the long picture plays only for an account that finished its setup just now
  bool _startsIntro(BuildContext context, AuthController auth) {
    final launch = LaunchScope.maybeOf(context);
    if (launch == null) return false;
    if (launch.stage.value == LaunchStage.closing) return true;
    final setUp =
        _settingUpUid != null && _settingUpUid == auth.currentUser?.uid;
    _settingUpUid = null;
    // a profile that only arrived late was not completed on this device
    if (!setUp || !context.read<AppState>().profileComplete) return false;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) launch.startFirstRun(reduceMotion: reduceMotion);
    });
    return true;
  }

  Widget _buildForProfile(
    BuildContext context,
    AuthController auth,
    Map<String, dynamic> profileData,
  ) {
    final onboardingDone = _isSetUp(profileData);
    if (onboardingDone && _nameIn(profileData).isEmpty) {
      return _guardedLoader(context, auth);
    }

    if (!onboardingDone) {
      _settingUpUid = auth.currentUser?.uid;
      return _screen(
        ProfileSetupScreen(
          onSignOut: () => unawaited(signOutAndReset(context)),
        ),
      );
    }
    if (_startsIntro(context, auth)) {
      // home waits until the picture covers the page it replaces
      return _buildLoader(context, startsIntro: true);
    }

    return Consumer<AppState>(
      builder: (context, state, _) {
        if (auth.currentUser != null && !state.isLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || state.isLoaded) return;
            unawaited(state.load());
          });
        }

        if (!state.isLoaded || !state.isHydrated) {
          return _guardedLoader(
            context,
            auth,
            onRetry: () => state.load(force: true),
          );
        }

        final profile = auth.profile;
        if (profile != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            unawaited(state.applyRemoteProfile(profile));
            LaunchScope.read(context)?.onAccent?.call(state.accentColor);
          });
        }
        final uid = auth.currentUser!.uid;
        return LaunchMarker(
          view: LaunchView.home,
          child: OpenedDayTracker(
            key: ValueKey(uid),
            isReady: () =>
                auth.currentUser?.uid == uid &&
                LocalDatabase.instance.currentUid == uid &&
                auth.isSyncReady &&
                auth.isProfileReady &&
                !auth.isBootstrapping &&
                !auth.isSigningOut,
            record: (day) => LocalDatabase.instance.recordOpenedDay(uid, day),
            onOpened: (added) {
              state.refreshStreak();
              if (added) unawaited(context.read<SyncService>().pushNow());
            },
            builder: (_, day) => AppShell(openedDay: day),
          ),
        );
      },
    );
  }
}
