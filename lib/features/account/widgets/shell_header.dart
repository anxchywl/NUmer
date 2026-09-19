import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../screens/settings_screen.dart';
import 'universal_avatar.dart';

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
      avatar: const _OwnAvatar(),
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
  const ShellAvatarButton({super.key, this.frame});

  // what stands around the avatar and is pressed with it
  final Widget Function(Widget avatar)? frame;

  @override
  Widget build(BuildContext context) {
    const avatar = _OwnAvatar();
    return NumerIconAction(
      tooltip: AppLocalizations.of(context)!.settingsTooltip,
      onPressed: () => openSettings(context),
      icon: frame?.call(avatar) ?? avatar,
    );
  }
}

class _OwnAvatar extends StatelessWidget {
  const _OwnAvatar();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return UniversalAvatar(
      name: state.profileName,
      avatarIndex: state.profileAvatarIndex,
      avatarColorValue: state.profileAvatarColorValue,
      avatarImageBytes: state.profileAvatarImage,
      size: 32,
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
