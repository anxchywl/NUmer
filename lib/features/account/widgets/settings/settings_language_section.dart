import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_segment.dart';

class SettingsLanguageSection extends StatelessWidget {
  const SettingsLanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(l10n.language, _languageSelector(context)),
        _section(l10n.weekStartsOn, _weekStartSelector(context)),
      ],
    );
  }

  Widget _section(String title, Widget selector) {
    return NumerSection(
      title: title,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
        child: selector,
      ),
    );
  }

  Widget _languageSelector(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    return SettingsSegments<String>(
      segments: [
        settingsSegment('ru', 'Русский', singleLine: true),
        settingsSegment('en', 'English', singleLine: true),
        settingsSegment('kk', 'Қазақша', singleLine: true),
      ],
      selected: current,
      onSelected: (code) async {
        if (code == current) return;
        await context.read<AppState>().setLocale(Locale(code));
      },
    );
  }

  Widget _weekStartSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsSegments<WeekStart>(
      segments: [
        settingsSegment(WeekStart.monday, l10n.mon),
        settingsSegment(WeekStart.sunday, l10n.sun),
      ],
      selected: context.watch<AppState>().weekStart,
      onSelected: (day) => context.read<AppState>().setWeekStart(day),
    );
  }
}
