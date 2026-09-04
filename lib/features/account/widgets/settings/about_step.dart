import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/value_row.dart';

import 'settings_step.dart';

class AboutStep extends StatelessWidget {
  const AboutStep({
    super.key,
    required this.info,
    this.privacyUrl = privacyPolicyUrl,
    this.launch = launchUrl,
  });

  // null until it is read
  final PackageInfo? info;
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
    final info = this.info;
    return SettingsStepBody(
      title: l10n.aboutTitle,
      children: [
        ValueRow(
          title: l10n.contactSupport,
          value: l10n.settingsWrite,
          onTap: () => _open(
            context,
            Uri(scheme: 'mailto', path: supportEmail),
            LaunchMode.platformDefault,
          ),
        ),
        if (privacyUrl.isNotEmpty)
          ValueRow(
            title: l10n.privacyPolicy,
            value: l10n.settingsRead,
            onTap: () => _open(
              context,
              Uri.parse(privacyUrl),
              LaunchMode.externalApplication,
            ),
          ),
        ValueRow(
          title: l10n.appVersion,
          value: info == null ? '' : '${info.version} (${info.buildNumber})',
          onTap: null,
        ),
      ],
    );
  }
}
