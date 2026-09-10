import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import 'settings_panel.dart';

class MorePanel extends StatelessWidget {
  const MorePanel({
    super.key,
    required this.onExport,
    this.privacyUrl = privacyPolicyUrl,
    this.launch = launchUrl,
  });

  final VoidCallback onExport;
  final String privacyUrl;
  final Future<bool> Function(Uri url, {LaunchMode mode}) launch;

  Future<void> _open(BuildContext context, Uri uri, LaunchMode mode) async {
    final opened = await launch(uri, mode: mode);
    if (opened || !context.mounted) return;
    showAppMessage(
      context,
      AppLocalizations.of(context)!.linkOpenFailed,
      isError: true,
    );
  }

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
          icon: Icons.email_outlined,
          title: l10n.contactSupport,
          onTap: () => _open(
            context,
            Uri(scheme: 'mailto', path: supportEmail),
            LaunchMode.platformDefault,
          ),
        ),
        if (privacyUrl.isNotEmpty)
          SettingsRow(
            icon: Icons.lock_outline,
            title: l10n.privacyPolicy,
            onTap: () => _open(
              context,
              Uri.parse(privacyUrl),
              LaunchMode.externalApplication,
            ),
          ),
      ],
    );
  }
}
