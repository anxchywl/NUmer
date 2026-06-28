import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'universal_avatar.dart';

const double _avatarSize = 48;

class ProfilePreview extends StatelessWidget {
  const ProfilePreview({
    super.key,
    required this.name,
    required this.goal,
    this.avatarIndex,
    this.avatarColorValue,
  });

  final String name;
  final String goal;
  final int? avatarIndex;
  final int? avatarColorValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: NumerSpace.xl),
      child: Row(
        children: [
          UniversalAvatar(
            name: name,
            avatarIndex: avatarIndex,
            avatarColorValue: avatarColorValue,
            size: _avatarSize,
          ),
          const SizedBox(width: NumerSpace.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? l10n.yourName : name,
                  style: context.text.rowTitle,
                ),
                const SizedBox(height: NumerSpace.xs),
                Text(
                  goal.isEmpty ? l10n.addPersonalGoal : goal,
                  style: context.text.meta,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
