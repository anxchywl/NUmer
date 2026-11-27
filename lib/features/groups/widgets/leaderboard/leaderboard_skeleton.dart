import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'leaderboard_board.dart';
import 'spot_layout.dart';

// a long board fills the screen before its last row
const _mostMembers = 10;
const _captionTop = 14.0;

// the podium and the rows of a board that is still on its way
class LeaderboardSkeleton extends StatelessWidget {
  const LeaderboardSkeleton({super.key, required this.members});

  final int members;

  @override
  Widget build(BuildContext context) {
    final shown = members.clamp(1, _mostMembers);
    return NumerSkeletonShape(
      child: BoardRoom(
        members: shown,
        builder: (context, layout) => [
          for (var index = 0; index < shown; index++)
            index < podiumPlaces
                ? _onPodium(context, layout, index)
                : _row(context, layout, index),
        ],
      ),
    );
  }

  Widget _onPodium(BuildContext context, SpotLayout layout, int index) {
    final spot = layout.spot(index);
    final width = max(layout.captionRoom, spot.ring * 2);
    return Positioned(
      left: spot.center.dx - width / 2,
      top: spot.center.dy - spot.ring,
      width: width,
      child: Column(
        children: [
          NumerSkeletonBox.circle(spot.ring * 2),
          const SizedBox(height: _captionTop),
          NumerSkeletonLine(context.text.itemStrong, width: 72),
          NumerSkeletonLine(context.text.labelStrong, width: 48),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, SpotLayout layout, int index) {
    final spot = layout.spot(index);
    return Positioned.fromRect(
      rect: spot.box,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(NumerRadius.tile),
        ),
        child: Row(
          children: [
            const SizedBox(width: NumerSpace.lg),
            NumerSkeletonLine(context.text.itemStrong, width: 12),
            SizedBox(width: rowAvatarX - spot.radius - NumerSpace.lg - 12),
            NumerSkeletonBox.circle(spot.radius * 2),
            const SizedBox(width: 14),
            Expanded(child: _words(context, layout)),
            const SizedBox(width: 52),
          ],
        ),
      ),
    );
  }

  Widget _words(BuildContext context, SpotLayout layout) {
    final name = NumerSkeletonLine(context.text.itemStrong, share: 0.6);
    if (layout.isStacked) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [name, NumerSkeletonLine(context.text.label, share: 0.4)],
      );
    }
    return Row(
      children: [
        Expanded(child: name),
        NumerSkeletonLine(context.text.item, width: 48),
      ],
    );
  }
}
