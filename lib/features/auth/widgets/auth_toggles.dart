import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _target = 48.0;

class AuthLanguageToggle extends StatelessWidget {
  const AuthLanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, name, next) = switch (l10n.localeName) {
      'en' => ('EN', l10n.english, 'ru'),
      'ru' => ('РУ', l10n.russian, 'kk'),
      _ => ('ҚАЗ', l10n.kazakh, 'en'),
    };

    return _Toggle(
      label: '${l10n.language}, $name',
      onTap: () => context.read<AppState>().setLocale(Locale(next)),
      child: Text(label, style: context.text.action),
    );
  }
}

class AuthThemeToggle extends StatelessWidget {
  const AuthThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mode = context.watch<AppState>().themeMode;
    final (icon, name) = switch (mode) {
      ThemeMode.system => (Icons.settings_suggest_outlined, l10n.system),
      ThemeMode.light => (Icons.light_mode_outlined, l10n.light),
      ThemeMode.dark => (Icons.dark_mode_outlined, l10n.dark),
    };
    const modes = ThemeMode.values;
    final next = modes[(mode.index + 1) % modes.length];

    return _Toggle(
      label: '${l10n.appearance}, $name',
      onTap: () => context.read<AppState>().setThemeMode(next),
      child: Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  void _tap() {
    FocusManager.instance.primaryFocus?.unfocus();
    onTap();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    onTap: _tap,
    excludeSemantics: true,
    child: NumerPressable(
      touch: NumerTouch.pick,
      onTap: _tap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: _target,
          minHeight: _target,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    ),
  );
}
