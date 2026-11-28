import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../data/sign_out.dart';
import '../widgets/settings/settings_about_section.dart';
import '../widgets/settings/settings_appearance_section.dart';
import '../widgets/settings/settings_delete_section.dart';
import '../widgets/settings/settings_display_section.dart';
import '../widgets/settings/settings_identity_card.dart';
import '../widgets/settings/settings_language_section.dart';
import '../widgets/settings/settings_notifications_section.dart';
import '../widgets/settings/settings_profile_section.dart';
import '../widgets/settings/settings_switches_section.dart';

// the app bar stops scaling its title here
const double _maxTitleScale = 1.34;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _signOut() async {
    final navigator = Navigator.of(context, rootNavigator: true);
    await signOutAndReset(context);
    navigator.popUntil((route) => route.isFirst);
  }

  Widget _page(BuildContext context, Widget body) {
    // a long title wraps to two lines, which need the bar to grow with the text
    final scaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: _maxTitleScale);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: scaler.scale(kToolbarHeight),
        title: Text(
          AppLocalizations.of(context)!.settingsTitle,
          style: context.text.screenTitle,
          maxLines: 2,
        ),
      ),
      body: body,
    );
  }

  Widget _signedOut(BuildContext context) {
    return _page(
      context,
      Center(
        child: Text(AppLocalizations.of(context)!.pleaseSignInToViewAccount),
      ),
    );
  }

  // each section pads its own sides, a list padding would indent the blocks twice
  List<Widget> _sections(String uid) {
    return [
      SettingsIdentityCard(onSignOut: _signOut),
      const SettingsProfileSection(),
      const SettingsAppearanceSection(),
      const SettingsLanguageSection(),
      const SettingsDisplaySection(),
      SettingsNotificationsSection(uid: uid),
      const SettingsSwitchesSection(),
      const SettingsAboutSection(),
      SettingsDeleteSection(hostContext: context),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthController>().currentUser?.uid;
    if (uid == null) {
      return _signedOut(context);
    }

    return _page(
      context,
      ListView(
        padding: EdgeInsets.only(
          top: NumerSpace.lg,
          bottom: MediaQuery.paddingOf(context).bottom + NumerSpace.xl,
        ),
        children: _sections(uid),
      ),
    );
  }
}
