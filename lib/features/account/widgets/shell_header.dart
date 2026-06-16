import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../screens/settings_screen.dart';
import 'universal_avatar.dart';

class ShellHeader extends StatelessWidget {
  const ShellHeader({super.key, required this.title, this.actions = const []});

  final Widget title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final name = state.profileName?.trim() ?? '';
    return NumerShellHeader(
      title: title,
      actions: actions,
      avatar: UniversalAvatar(
        name: name,
        avatarIndex: state.profileAvatarIndex,
        avatarColorValue: state.profileAvatarColorValue,
        alwaysShowSilhouette: true,
        size: 32,
      ),
      avatarTooltip: AppLocalizations.of(context)!.settingsTooltip,
      onAvatarPressed: () => openSettings(context),
    );
  }
}

// the user's own avatar, for a header that is not a ShellHeader
class ShellAvatarButton extends StatelessWidget {
  const ShellAvatarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return IconButton(
      tooltip: AppLocalizations.of(context)!.settingsTooltip,
      onPressed: () => openSettings(context),
      icon: SizedBox.square(
        dimension: 32,
        child: UniversalAvatar(
          name: state.profileName?.trim() ?? '',
          avatarIndex: state.profileAvatarIndex,
          avatarColorValue: state.profileAvatarColorValue,
          alwaysShowSilhouette: true,
          size: 32,
        ),
      ),
    );
  }
}

Future<void> openSettings(BuildContext context) async {
  // a second tap lands before settings covers the avatar
  if (ModalRoute.of(context)?.isCurrent == false) return;
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/settings'),
      builder: (_) => const SettingsScreen(),
    ),
  );
}
