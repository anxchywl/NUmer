import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/app_icon/app_icon.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../data/avatar_motion.dart';
import '../accent_color_picker.dart';
import '../streak/streak_level.dart';
import 'alerts_step.dart';
import 'choice_step.dart';
import 'settings_panel.dart';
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

// the user, the app and the study, each on its own panel
class LookPanel extends StatelessWidget {
  const LookPanel({super.key, required this.uid, required this.onOpen});

  final String uid;
  final ValueChanged<SettingsStep> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    final tabs = [
      for (final tab in context.read<TabCatalog>().of(context)) tab.id,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.md,
      children: [
        SettingsPanel(
          children: [
            SettingsRow(
              icon: Icons.star_outline_rounded,
              title: l10n.streakLevels,
              value: l10n.streakLevelOf(
                streakLevelOf(state.streakCount),
                streakLevels.length,
              ),
              onTap: () => onOpen(SettingsStep.streak),
            ),
            if (watchMarketplaceVisible(context, uid))
              SettingsRow(
                icon: Icons.storefront_outlined,
                title: l10n.moduleMutoTitle,
                value: watchMarketplaceContactsLabel(context, uid),
                onTap: () => onOpen(SettingsStep.marketplace),
              ),
            if (watchTelegramVisible(context, uid))
              SettingsRow(
                icon: Icons.send_outlined,
                title: l10n.telegramTitle,
                value: watchTelegramLabel(context, uid),
                valueFlex: 4,
                onTap: () => onOpen(SettingsStep.telegram),
              ),
          ],
        ),
        SettingsPanel(
          children: [
            SettingsRow(
              icon: Icons.dark_mode_outlined,
              title: l10n.appearance,
              value: _labelOf(_themes(l10n), state.themeMode),
              onTap: () => onOpen(SettingsStep.look),
            ),
            SettingsRow(
              icon: Icons.space_dashboard_outlined,
              title: l10n.tabsTitle,
              value: '${context.watch<TabOrder>().shown(tabs).length}',
              onTap: () => onOpen(SettingsStep.tabs),
            ),
            SettingsRow(
              icon: Icons.language,
              title: l10n.language,
              value: _labelOf(_languages, l10n.localeName),
              onTap: () => onOpen(SettingsStep.language),
            ),
            SettingsRow(
              icon: Icons.notifications_outlined,
              title: l10n.notificationsTitle,
              value: watchAlertsLabel(context, uid),
              onTap: () => onOpen(SettingsStep.alerts),
            ),
            SettingsRow(
              icon: Icons.touch_app_outlined,
              title: l10n.touchFeedbackTitle,
              onTap: () => onOpen(SettingsStep.touch),
            ),
          ],
        ),
        SettingsPanel(
          children: [
            SettingsRow(
              icon: Icons.calendar_today_outlined,
              title: l10n.weekStartsOn,
              value: _labelOf(_weekStarts(l10n), state.weekStart),
              onTap: () => onOpen(SettingsStep.week),
            ),
            SettingsRow(
              icon: Icons.linear_scale,
              title: l10n.displayProgressBar,
              value: _labelOf(_progressViews(l10n), state.progressView),
              onTap: () => onOpen(SettingsStep.progress),
            ),
            SettingsRow(
              icon: Icons.ios_share_outlined,
              title: l10n.exportToCalendar,
              onTap: () => onOpen(SettingsStep.export),
            ),
          ],
        ),
      ],
    );
  }
}

class LookStep extends StatefulWidget {
  const LookStep({super.key});

  @override
  State<LookStep> createState() => _LookStepState();
}

class _LookStepState extends State<LookStep> {
  late final AppState _state = context.read<AppState>();
  late final AppIcon _icon = context.read<AppIcon>();
  late final (Color, bool) _before = (_state.accentColor, _icon.isOn);
  bool _isMixing = false;

  @override
  void initState() {
    super.initState();
    _before;
  }

  // once for all the colours tried here, the phone shows a message each time.
  // the palette hands over its last colour just before
  @override
  void dispose() {
    scheduleMicrotask(() {
      final (accent, wasOn) = _before;
      if (wasOn == _icon.isOn && (!wasOn || accent == _state.accentColor)) {
        return;
      }
      unawaited(_icon.follow(_state.accentColor));
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NumerStepMorph(
    hasSize: false,
    child: _isMixing
        ? AccentMixer(
            key: const ValueKey('mixer'),
            onDone: () => setState(() => _isMixing = false),
          )
        : KeyedSubtree(key: const ValueKey('look'), child: _look(context)),
  );

  Widget _look(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    final motion = context.watch<AvatarMotion>();
    final icon = context.watch<AppIcon>();
    final themes = _themes(l10n);
    return SettingsStepBody(
      title: l10n.appearance,
      children: [
        NumerModeSwitch(
          labels: [for (final (_, label) in themes) label],
          selected: themes.indexWhere((theme) => theme.$1 == state.themeMode),
          onSelect: (index) => state.setThemeMode(themes[index].$1),
        ),
        const SizedBox(height: NumerSpace.md),
        AccentColorPicker(onMix: () => setState(() => _isMixing = true)),
        const SizedBox(height: NumerSpace.sm),
        NumerSwitchRow(
          title: l10n.iconInAccent,
          isOn: icon.isOn,
          onChanged: icon.set,
        ),
        NumerSwitchRow(
          title: l10n.avatarAnimations,
          isOn: motion.isOn,
          onChanged: motion.set,
        ),
      ],
    );
  }
}

class LanguageStep extends StatelessWidget {
  const LanguageStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    return ChoiceStep(
      title: l10n.language,
      choices: _languages,
      // the phone decides until one is chosen
      selected: state.locale?.languageCode ?? l10n.localeName,
      onSelected: (code) => state.setLocale(Locale(code)),
    );
  }
}

class WeekStartStep extends StatelessWidget {
  const WeekStartStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    return ChoiceStep(
      title: l10n.weekStartsOn,
      choices: _weekStarts(l10n),
      selected: state.weekStart,
      onSelected: state.setWeekStart,
    );
  }
}

class ProgressStep extends StatelessWidget {
  const ProgressStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    return ChoiceStep(
      title: l10n.displayProgressBar,
      choices: _progressViews(l10n),
      selected: state.progressView,
      onSelected: state.setProgressView,
    );
  }
}
