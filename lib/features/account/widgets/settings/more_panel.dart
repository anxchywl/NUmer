import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/core/navigation/tour_replay.dart';
import 'package:numer_app/features/terms/terms.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_panel.dart';

const _target = 48.0;

class MorePanel extends StatelessWidget {
  const MorePanel({
    super.key,
    required this.onNoMail,
    this.privacyUrl = privacyPolicyUrl,
    this.launch = launchUrl,
  });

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.sm,
      children: [
        SettingsPanel(
          children: [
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
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            if (privacyUrl.isNotEmpty)
              _link(context, l10n.privacyPolicy, () => _open(privacyUrl)),
            _link(context, l10n.termsTitle, () => showTermsSheet(context)),
          ],
        ),
      ],
    );
  }

  Widget _link(BuildContext context, String title, VoidCallback onTap) =>
      NumerPressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _target),
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(title, style: context.text.label),
          ),
        ),
      );
}
