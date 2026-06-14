import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/loading_guard.dart';
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/app/update_required_screen.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/terms/terms.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/loading_screen.dart';

// picks which screen to show based on auth, email verification and profile state
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Widget _buildLoader(BuildContext context, {String? message}) {
    // Use exact native splash colors to avoid flicker: #FFFFFF (light) / #121212 (dark)
    final appState = context.read<AppState>();
    final mode = appState.effectiveThemeMode;
    final systemBrightness = MediaQuery.of(context).platformBrightness;
    final isDark =
        mode == ThemeMode.dark ||
        (mode == ThemeMode.system && systemBrightness == Brightness.dark);

    // Match native splash colors exactly
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFFFFFFF);
    final fgColor = isDark ? Colors.white70 : Colors.black87;

    final resolvedMessage =
        message ??
        AppLocalizations.of(context)?.loadingProfile ??
        'Loading your profile';
    return LoadingScreen(
      message: resolvedMessage,
      backgroundColor: bgColor,
      foregroundColor: fgColor,
    );
  }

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
            ? UpdateRequiredScreen(onRecheck: () => config.refresh(force: true))
            : _buildForAuthState(context, auth);
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: child,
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
          'You were signed out because your account became active on another device.',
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
      return const AuthScreen();
    }

    if (auth.requiresEmailVerification) {
      final appState = context.read<AppState>();
      if (appState.isLoaded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.read<AppState>().unload();
        });
      }
      return const EmailCodeScreen();
    }

    // a failed preparation never becomes ready, so its error comes before the loader
    if (auth.preparationFailed) {
      return LoadFailedView(
        message: authErrorText(
          AppLocalizations.of(context)!,
          auth.lastPreparationError!,
        ),
        onRetry: () => unawaited(auth.retryPreparation()),
        onSignOut: () => unawaited(signOutAndReset(context)),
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

    return TermsGate(
      key: ValueKey(uid),
      uid: uid,
      profile: profileData,
      onAccepted: () => unawaited(context.read<SyncService>().pushNow()),
      onSignOut: () => unawaited(signOutAndReset(context)),
      child: _buildForProfile(context, auth, profileData),
    );
  }

  Widget _buildForProfile(
    BuildContext context,
    AuthController auth,
    Map<String, dynamic> profileData,
  ) {
    final remoteName =
        (profileData['profileName'] as String?)?.trim() ??
        (profileData['displayName'] as String?)?.trim() ??
        '';
    final onboardingDone =
        profileData['onboardingCompleted'] == true ||
        profileData['profileComplete'] == true ||
        remoteName.isNotEmpty;
    if (onboardingDone && remoteName.isEmpty) {
      return _guardedLoader(context, auth);
    }

    if (!onboardingDone) {
      return const ProfileSetupScreen();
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
          });
        }
        return const AppShell();
      },
    );
  }
}
