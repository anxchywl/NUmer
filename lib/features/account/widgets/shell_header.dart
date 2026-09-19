import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../screens/settings_screen.dart';
import 'own_avatar.dart';
import 'streak/streak_avatar.dart';

const _size = 32.0;

class ShellHeader extends StatelessWidget {
  const ShellHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.editing,
  });

  final Widget title;
  final List<Widget> actions;

  // stands in for the actions and the avatar while the page is edited
  final Widget? editing;

  @override
  Widget build(BuildContext context) {
    // a tab without a place in the bar is opened over the others
    final isPage = ModalRoute.canPopOf(context) ?? false;
    return NumerShellHeader(
      title: title,
      actions: actions,
      avatar: const StreakAvatar(
        size: _size,
        child: OwnAvatar(size: _size),
      ),
      avatarTooltip: AppLocalizations.of(context)!.settingsTooltip,
      onAvatarPressed: () => openSettings(context),
      editing: editing,
      leading: isPage
          ? NumerIconAction(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const BackButtonIcon(),
            )
          : null,
    );
  }
}

// the user's own avatar, for a header that is not a ShellHeader
class ShellAvatarButton extends StatelessWidget {
  const ShellAvatarButton({super.key});

  @override
  Widget build(BuildContext context) {
    return NumerIconAction(
      tooltip: AppLocalizations.of(context)!.settingsTooltip,
      onPressed: () => openSettings(context),
      icon: const StreakAvatar(
        size: _size,
        child: OwnAvatar(size: _size),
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
