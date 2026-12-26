import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/core/navigation/tour_replay.dart';
import 'package:numer_app/features/terms/terms.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_panel.dart';

class MorePanel extends StatelessWidget {
  const MorePanel({
    super.key,
    required this.onExport,
    required this.onNoMail,
    this.privacyUrl = privacyPolicyUrl,
    this.launch = launchUrl,
  });

  final VoidCallback onExport;

  // no app on the phone writes the mail
  final VoidCallback onNoMail;
  final String privacyUrl;
  final Future<bool> Function(Uri url, {LaunchMode mode}) launch;

  Future<void> _write() async {
    final uri = Uri(scheme: 'mailto', path: supportEmail);
    if (!await launch(uri)) onNoMail();
  }

  Future<void> _open(String url) =>
      launch(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsPanel(
      children: [
        SettingsRow(
          icon: Icons.ios_share_outlined,
          title: l10n.exportToCalendar,
          onTap: onExport,
        ),
        SettingsRow(
          icon: Icons.play_circle_outline_rounded,
          title: l10n.tourAgain,
          onTap: TourReplay.instance.ask,
        ),
        SettingsRow(
          icon: Icons.email_outlined,
          title: l10n.contactSupport,
          onTap: _write,
        ),
        if (privacyUrl.isNotEmpty)
          SettingsRow(
            icon: Icons.lock_outline,
            title: l10n.privacyPolicy,
            onTap: () => _open(privacyUrl),
          ),
        SettingsRow(
          icon: Icons.description_outlined,
          title: l10n.termsTitle,
          onTap: () => showTermsSheet(context),
        ),
      ],
    );
  }
}
