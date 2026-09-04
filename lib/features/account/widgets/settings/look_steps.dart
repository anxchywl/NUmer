import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/value_row.dart';

import '../accent_color_picker.dart';
import 'settings_step.dart';

const _languages = [('en', 'English'), ('ru', 'Русский'), ('kk', 'Қазақша')];

List<(ThemeMode, String)> _themes(AppLocalizations l10n) => [
  (ThemeMode.light, l10n.light),
  (ThemeMode.system, l10n.system),
  (ThemeMode.dark, l10n.dark),
];

List<(WeekStart, String)> _weekStarts(AppLocalizations l10n) => [
  (WeekStart.monday, l10n.monday),
  (WeekStart.sunday, l10n.sunday),
];

List<(ProgressView, String)> _progressViews(AppLocalizations l10n) => [
  (ProgressView.off, l10n.off),
  (ProgressView.day, l10n.dayGoalLabel),
  (ProgressView.week, l10n.weekGoalLabel),
];

String _labelOf<T>(List<(T, String)> choices, T value) =>
    choices.firstWhere((choice) => choice.$1 == value).$2;

String themeLabel(AppLocalizations l10n, ThemeMode mode) =>
    _labelOf(_themes(l10n), mode);

class LookStep extends StatelessWidget {
  const LookStep({super.key, required this.onOpen});

  final ValueChanged<SettingsStep> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    return SettingsStepBody(
      title: l10n.appearance,
      children: [
        SettingsChooser(
          choices: _themes(l10n),
          selected: state.themeMode,
          onSelected: state.setThemeMode,
        ),
        const SizedBox(height: NumerSpace.md),
        const AccentColorPicker(),
        const SizedBox(height: NumerSpace.sm),
        ValueRow(
          title: l10n.language,
          value: _labelOf(_languages, l10n.localeName),
          onTap: () => onOpen(SettingsStep.language),
        ),
        ValueRow(
          title: l10n.weekStartsOn,
          value: _labelOf(_weekStarts(l10n), state.weekStart),
          onTap: () => onOpen(SettingsStep.week),
        ),
        ValueRow(
          title: l10n.displayProgressBar,
          value: _labelOf(_progressViews(l10n), state.progressView),
          onTap: () => onOpen(SettingsStep.progress),
        ),
      ],
    );
  }
}

class LanguageStep extends StatelessWidget {
  const LanguageStep({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsStepBody(
      title: l10n.language,
      onBack: onBack,
      children: [
        SettingsChooser(
          choices: _languages,
          selected: l10n.localeName,
          onSelected: (code) =>
              context.read<AppState>().setLocale(Locale(code)),
        ),
      ],
    );
  }
}

class WeekStartStep extends StatelessWidget {
  const WeekStartStep({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    return SettingsStepBody(
      title: l10n.weekStartsOn,
      onBack: onBack,
      children: [
        SettingsChooser(
          choices: _weekStarts(l10n),
          selected: state.weekStart,
          onSelected: state.setWeekStart,
        ),
      ],
    );
  }
}

class ProgressStep extends StatelessWidget {
  const ProgressStep({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    return SettingsStepBody(
      title: l10n.displayProgressBar,
      onBack: onBack,
      children: [
        SettingsChooser(
          choices: _progressViews(l10n),
          selected: state.progressView,
          onSelected: (view) {
            HapticFeedback.selectionClick();
            state.setProgressView(view);
          },
        ),
      ],
    );
  }
}
