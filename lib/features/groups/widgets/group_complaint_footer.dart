import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

// group names and descriptions have no report button, so complaints go to support
class GroupComplaintFooter extends StatelessWidget {
  const GroupComplaintFooter({super.key, this.launch = launchUrl});

  final Future<bool> Function(Uri uri) launch;

  Future<void> _write(BuildContext context) async {
    final opened = await launch(Uri(scheme: 'mailto', path: supportEmail));
    if (opened || !context.mounted) return;
    showAppMessage(
      context,
      AppLocalizations.of(context)!.linkOpenFailed,
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        NumerSpace.lg,
        NumerSpace.sm,
        NumerSpace.lg,
        tabBarClearance(context),
      ),
      child: Center(
        child: NumerPressable(
          onTap: () => _write(context),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            child: Text(
              AppLocalizations.of(context)!.groupComplaint(supportEmail),
              textAlign: TextAlign.center,
              style: context.text.labelStrong.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
