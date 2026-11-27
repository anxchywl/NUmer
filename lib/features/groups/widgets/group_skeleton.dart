import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'group_leaderboard.dart';
import 'leaderboard/leaderboard_skeleton.dart';

// the size of most groups, a known one says its own
const _members = 6;
const _titleHeight = 48.0;

// a group before anything about it is known
class GroupSkeleton extends StatelessWidget {
  const GroupSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // the words are always the same, only the group behind them is missing
        IgnorePointer(
          child: ExcludeSemantics(
            child: NumerModeSwitch(
              labels: periodLabels(l10n),
              selected: 0,
              onSelect: (_) {},
            ),
          ),
        ),
        const SizedBox(height: periodGap),
        NumerSkeletonShape(
          child: Center(
            child: NumerSkeletonLine(context.text.label, width: 56),
          ),
        ),
        const SizedBox(height: NumerSpace.xl),
        const LeaderboardSkeleton(members: _members),
      ],
    );
  }
}

// the row with the name of a further group
class GroupTitleSkeleton extends StatelessWidget {
  const GroupTitleSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _titleHeight,
    child: NumerSkeletonShape(
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: NumerSkeletonLine(context.text.heading, width: 160),
      ),
    ),
  );
}
