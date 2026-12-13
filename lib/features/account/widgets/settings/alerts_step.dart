import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/notifications/phone_settings.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/spring_size.dart';

import 'settings_step.dart';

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

class AlertsStep extends StatefulWidget {
  const AlertsStep({
    super.key,
    required this.uid,
    this.openSettings = openNotificationSettings,
  });

  final String uid;
  final Future<void> Function() openSettings;

  @override
  State<AlertsStep> createState() => _AlertsStepState();
}

class _AlertsStepState extends State<AlertsStep> {
  late final AppLifecycleListener _lifecycle;
  bool _isBlocked = false;

  @override
  void initState() {
    super.initState();
    // the way back from the settings of the phone
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final permission = context.read<NotificationPermission?>();
    if (permission == null) return;
    final isBlocked = await permission.isBlocked();
    if (mounted) setState(() => _isBlocked = isBlocked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final alerts = _watchAlerts(context, widget.uid);
    return SpringSize(
      child: SettingsStepBody(
        title: l10n.notificationsTitle,
        children: [
          for (final alert in alerts)
            NumerSwitchRow(
              title: alert.title,
              isOn: alert.isOn,
              onChanged: alert.onChanged,
            ),
          if (_isBlocked && alerts.any((alert) => alert.isOn))
            Center(
              child: TextButton(
                onPressed: widget.openSettings,
                child: Text(
                  l10n.notificationsBlocked,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
