import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_app/features/auth/data/auth_service.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../widgets/login_form.dart';
import '../widgets/register_form.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  bool _showLogin = true;
  double _horizontalDragDistance = 0;
  final _focus = NumerSheetFocusMode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SheetFocusBuilder(focus: _focus, builder: _page);

  Widget _page(BuildContext context) {
    final isTyping = _focus.hidesChrome;
    final auth = context.watch<AuthController>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Container(
        color: colors.surface,
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NumerFocusFold(
                          hidden: isTyping,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(width: 12),
                                  Text(
                                    'NUmer',
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 260),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) {
                                  final tween =
                                      Tween<Offset>(
                                        begin: const Offset(0, 0.12),
                                        end: Offset.zero,
                                      ).chain(
                                        CurveTween(curve: Curves.easeOutCubic),
                                      );
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: animation.drive(tween),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  _showLogin
                                      ? AppLocalizations.of(
                                          context,
                                        )!.loginSubtitle
                                      : AppLocalizations.of(
                                          context,
                                        )!.registerSubtitle,
                                  key: ValueKey<bool>(_showLogin),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: colors.outlineVariant),
                            boxShadow: [
                              BoxShadow(
                                color: colors.shadow.withAlpha(
                                  ((theme.brightness == Brightness.dark
                                              ? 0.5
                                              : 0.08) *
                                          255)
                                      .round(),
                                ),
                                blurRadius: 40,
                                offset: const Offset(0, 18),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 28, 28, 36),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (auth.isBusy)
                                  const LinearProgressIndicator(minHeight: 2),
                                if (auth.isBusy) const SizedBox(height: 16),
                                NumerFocusFold(
                                  hidden: isTyping,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      ModeSwitch(
                                        labels: [
                                          AppLocalizations.of(context)!.signIn,
                                          AppLocalizations.of(
                                            context,
                                          )!.register,
                                        ],
                                        selected: _showLogin ? 0 : 1,
                                        onSelect: (index) {
                                          _focus.release();
                                          setState(
                                            () => _showLogin = index == 0,
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 28),
                                    ],
                                  ),
                                ),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final swipeThreshold = math.max(
                                      80.0,
                                      constraints.maxWidth * 0.18,
                                    );
                                    return GestureDetector(
                                      onHorizontalDragStart: (_) {
                                        _horizontalDragDistance = 0;
                                      },
                                      onHorizontalDragUpdate: (details) {
                                        _horizontalDragDistance +=
                                            details.delta.dx;
                                      },
                                      onHorizontalDragEnd: (details) {
                                        final velocity =
                                            details.velocity.pixelsPerSecond.dx;
                                        final isSwipe =
                                            _horizontalDragDistance.abs() >=
                                                swipeThreshold ||
                                            velocity.abs() > 800;
                                        if (!isSwipe) return;

                                        final shouldShowLogin =
                                            velocity > 0 ||
                                            _horizontalDragDistance > 0;
                                        if (shouldShowLogin == _showLogin) {
                                          return;
                                        }

                                        _focus.release();
                                        setState(
                                          () => _showLogin = shouldShowLogin,
                                        );
                                      },
                                      onHorizontalDragCancel: () {
                                        _horizontalDragDistance = 0;
                                      },
                                      child: AnimatedSize(
                                        duration: const Duration(
                                          milliseconds: 260,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        alignment: Alignment.topCenter,
                                        clipBehavior: Clip.none,
                                        child: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 220,
                                          ),
                                          switchInCurve: Curves.easeOutCubic,
                                          switchOutCurve: Curves.easeInCubic,
                                          transitionBuilder:
                                              (child, animation) {
                                                final slideTween =
                                                    Tween<Offset>(
                                                      begin: Offset(
                                                        0,
                                                        _showLogin
                                                            ? 0.06
                                                            : -0.06,
                                                      ),
                                                      end: Offset.zero,
                                                    ).chain(
                                                      CurveTween(
                                                        curve:
                                                            Curves.easeOutCubic,
                                                      ),
                                                    );
                                                return FadeTransition(
                                                  opacity: animation,
                                                  child: SlideTransition(
                                                    position: animation.drive(
                                                      slideTween,
                                                    ),
                                                    child: child,
                                                  ),
                                                );
                                              },
                                          child: _showLogin
                                              ? LoginForm(
                                                  focus: _focus,
                                                  key: const ValueKey('login'),
                                                  isBusy: auth.isBusy,
                                                )
                                              : RegisterForm(
                                                  focus: _focus,
                                                  key: const ValueKey(
                                                    'register',
                                                  ),
                                                  isBusy: auth.isBusy,
                                                ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: _showLogin || isTyping
                              ? const SizedBox.shrink()
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 8),
                                    AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      transitionBuilder: (child, animation) =>
                                          FadeTransition(
                                            opacity: animation,
                                            child: child,
                                          ),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.afterCreatingAccount,
                                        key: const ValueKey(
                                          'afterCreatingAccount',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (!isTyping)
              Positioned(
                top: 16,
                left: 16,
                child: const SafeArea(child: _ThemeToggle()),
              ),
            if (!isTyping)
              Positioned(
                top: 16,
                right: 16,
                child: const SafeArea(child: _LanguageToggle()),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final languageCode = locale.languageCode;
    final label = languageCode == 'ru'
        ? 'РУ'
        : languageCode == 'kk'
        ? 'ҚАЗ'
        : 'EN';

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        FocusManager.instance.primaryFocus?.unfocus();
        const languages = ['en', 'ru', 'kk'];
        final currentIndex = languages.indexOf(languageCode);
        final nextIndex = currentIndex == -1
            ? 0
            : (currentIndex + 1) % languages.length;
        context.read<AppState>().setLocale(Locale(languages[nextIndex]));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withAlpha((0.6 * 255).round()),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.language,
              size: 16,
              color: Theme.of(context).colorScheme.primary.withAlpha(180),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final mode = state.themeMode;

    IconData icon;
    switch (mode) {
      case ThemeMode.system:
        icon = Icons.settings_suggest_outlined;
        break;
      case ThemeMode.light:
        icon = Icons.light_mode_outlined;
        break;
      case ThemeMode.dark:
        icon = Icons.dark_mode_outlined;
        break;
    }

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        FocusManager.instance.primaryFocus?.unfocus();
        ThemeMode next;
        if (mode == ThemeMode.system) {
          next = ThemeMode.light;
        } else if (mode == ThemeMode.light) {
          next = ThemeMode.dark;
        } else {
          next = ThemeMode.system;
        }
        context.read<AppState>().setThemeMode(next);
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withAlpha((0.6 * 255).round()),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.primary.withAlpha(180),
        ),
      ),
    );
  }
}
