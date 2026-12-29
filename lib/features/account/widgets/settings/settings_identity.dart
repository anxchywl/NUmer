import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../streak/streak_avatar.dart';
import '../universal_avatar.dart';

const _avatarSize = 72.0;
const _arrowSize = 24.0;

// who is signed in, opens the profile
class SettingsIdentity extends StatelessWidget {
  const SettingsIdentity({super.key, required this.onTap});

  // null until the profile is here
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final auth = context.watch<AuthController>();
    final l10n = AppLocalizations.of(context)!;
    final streak = state.streakCount;
    final own = state.profileName?.trim() ?? '';
    final name = own.isNotEmpty
        ? own
        : (auth.profile?['displayName'] as String? ??
                  auth.currentUser?.displayName ??
                  '')
              .trim();
    final login =
        auth.profile?['login'] as String? ?? auth.currentUser?.email ?? '';
    return NumerPressable(
      style: NumerPressStyle.tile,
      semanticLabel: [
        l10n.profile,
        name,
        login,
        if (streak > 0) '$streak ${l10n.homeDayStreak(streak)}',
      ].join(', '),
      onTap: onTap,
      child: Row(
        spacing: NumerSpace.xl,
        children: [
          Padding(
            // the count hangs below the ring
            padding: EdgeInsets.fromLTRB(
              NumerSpace.md,
              0,
              0,
              streak > 0 ? NumerSpace.lg : 0,
            ),
            child: StreakAvatar(
              size: _avatarSize,
              child: UniversalAvatar(
                name: name,
                avatarIndex: state.profileAvatarIndex,
                avatarColorValue: state.profileAvatarColorValue,
                avatarImageBytes: state.profileAvatarImage,
                size: _avatarSize,
                isLive: true,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.text.figureSmall),
                Text(login, style: context.text.label),
              ],
            ),
          ),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: _arrowSize,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
