import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/feedback/touch_feedback.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_step.dart';

class TouchStep extends StatelessWidget {
  const TouchStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final touch = context.watch<TouchFeedback>();
    return SettingsStepBody(
      title: l10n.touchFeedbackTitle,
      children: [
        NumerSwitchRow(
          title: l10n.touchSounds,
          isOn: touch.hasSounds,
          onChanged: touch.setSounds,
        ),
        NumerSwitchRow(
          title: l10n.touchVibration,
          isOn: touch.hasVibration,
          onChanged: touch.setVibration,
        ),
      ],
    );
  }
}
