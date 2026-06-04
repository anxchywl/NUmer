import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/l10n/app_localizations.dart';

class SettingsNotificationsSection extends StatelessWidget {
  const SettingsNotificationsSection({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    final campus = context.watch<CampusReminderSetting>();

    return NumerSection(
      title: l10n.notificationsTitle,
      child: NumerBlock(
        children: [
          _switchRow(
            title: l10n.notificationsSessions,
            subtitle: l10n.notificationsSessionsHint,
            value: state.sessionNotificationsEnabled,
            onChanged: state.setSessionNotificationsEnabled,
          ),
          _switchRow(
            title: l10n.notificationsGroups,
            subtitle: l10n.notificationsGroupsHint,
            value: state.allowNudges,
            onChanged: state.setAllowNudges,
          ),
          _switchRow(
            title: l10n.notificationsCampus,
            subtitle: l10n.notificationsCampusHint,
            value: campus.isOn(uid),
            onChanged: (on) => campus.set(uid, on),
          ),
        ],
      ),
    );
  }

  Widget _switchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => MergeSemantics(
    child: NumerRow(
      title: title,
      subtitle: subtitle,
      trailing: Switch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value),
    ),
  );
}
