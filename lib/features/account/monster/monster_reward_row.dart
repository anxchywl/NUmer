import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'data/monster_rewards.dart';
import 'monster_avatar.dart';
import 'monster_index.dart';

const _size = 48.0;

String rewardName(AppLocalizations l10n, MonsterReward reward) =>
    switch (reward.id) {
      'comet' => l10n.streakRewardComet,
      'planet' => l10n.streakRewardPlanet,
      'galaxy' => l10n.streakRewardGalaxy,
      _ => l10n.streakRewardSun,
    };

// the characters a streak has given, there is nothing without one
class MonsterRewardRow extends StatelessWidget {
  const MonsterRewardRow({
    super.key,
    required this.longest,
    required this.index,
    required this.onChanged,
  });

  // the longest streak so far, a broken one takes nothing back
  final int longest;
  final int? index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final earned = [
      for (final (at, reward) in monsterRewards.indexed)
        if (longest >= reward.from) (rewardAvatarIndex(at), reward),
    ];
    if (earned.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: NumerSpace.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: NumerSpace.md,
        children: [
          for (final (at, reward) in earned)
            NumerPressable(
              semanticLabel: rewardName(l10n, reward),
              selected: at == index,
              onTap: () => onChanged(at),
              child: AnimatedContainer(
                duration: NumerMotion.of(context, NumerMotion.base),
                padding: const EdgeInsets.all(3),
                decoration: ShapeDecoration(
                  shape: CircleBorder(
                    side: BorderSide(
                      width: 2,
                      color: at == index
                          ? scheme.primary
                          : scheme.primary.withValues(alpha: 0),
                    ),
                  ),
                ),
                child: MonsterView(number: at - monsterOffset, size: _size),
              ),
            ),
        ],
      ),
    );
  }
}
