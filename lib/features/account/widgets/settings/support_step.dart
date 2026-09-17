import 'package:flutter/material.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/copy_tile.dart';

import 'settings_step.dart';

// the address itself, for a phone without a mail app
class SupportStep extends StatelessWidget {
  const SupportStep({super.key});

  @override
  Widget build(BuildContext context) => SettingsStepBody(
    title: AppLocalizations.of(context)!.contactSupport,
    children: const [CopyTile(text: supportEmail)],
  );
}
