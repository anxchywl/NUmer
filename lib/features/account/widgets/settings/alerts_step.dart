import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_step.dart';

const _rowHeight = 56.0;

typedef _Alert = ({String title, bool isOn, ValueChanged<bool> onChanged});

List<_Alert> _watchAlerts(BuildContext context, String uid) {
  final l10n = AppLocalizations.of(context)!;
  final state = context.watch<AppState>();
  final campus = context.watch<CampusReminderSetting>();
  return [
    (
      title: l10n.notificationsSessions,
      isOn: state.sessionNotificationsEnabled,
      onChanged: state.setSessionNotificationsEnabled,
    ),
    (
      title: l10n.notificationsGroups,
      isOn: state.allowNudges,
      onChanged: state.setAllowNudges,
    ),
    (
      title: l10n.notificationsCampus,
      isOn: campus.isOn(uid),
      onChanged: (on) => campus.set(uid, on),
    ),
  ];
}

// how many are on, for the row that opens them
String watchAlertsLabel(BuildContext context, String uid) {
  final l10n = AppLocalizations.of(context)!;
  final alerts = _watchAlerts(context, uid);
  final count = alerts.where((alert) => alert.isOn).length;
  if (count == 0) return l10n.off;
  return count == alerts.length
      ? l10n.settingsAllOn
      : l10n.settingsCountOn(count);
}

class AlertsStep extends StatelessWidget {
  const AlertsStep({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsStepBody(
      title: l10n.notificationsTitle,
      children: [
        for (final alert in _watchAlerts(context, uid)) _AlertRow(alert),
      ],
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow(this.alert);

  final _Alert alert;

  void _set(bool isOn) {
    HapticFeedback.selectionClick();
    alert.onChanged(isOn);
  }

  // the whole row flips it, the switch alone is a small target
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _set(!alert.isOn),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _rowHeight),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(child: Text(alert.title, style: context.text.itemStrong)),
            Switch(value: alert.isOn, onChanged: _set),
          ],
        ),
      ),
    ),
  );
}
