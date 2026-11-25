import 'package:flutter/material.dart';

import '../../models/group_statistics.dart';
import '../group_arrival.dart';
import 'leaderboard_place.dart';
import 'place_parts.dart';
import 'spot_layout.dart';

const _maximumTextScale = 1.6;
const _cup = 32.0;

// the podium of the first three and a row for everybody else
class LeaderboardBoard extends StatelessWidget {
  const LeaderboardBoard({
    super.key,
    required this.groupId,
    required this.members,
    required this.uid,
    required this.hasNudges,
    required this.onOpen,
  });

  final String groupId;

  // ranked
  final List<MemberStudyData> members;
  final String uid;
  final bool hasNudges;
  final ValueChanged<MemberStudyData> onOpen;

  @override
  Widget build(BuildContext context) => BoardRoom(
    members: members.length,
    builder: (context, layout) => [
      Positioned(
        left: layout.cup.dx - _cup / 2,
        top: layout.cup.dy - _cup / 2,
        child: ArrivalPiece(
          order: 3,
          child: Icon(
            Icons.emoji_events,
            size: _cup,
            color: medalOf(context, 1),
          ),
        ),
      ),
      // the first place is painted over its neighbours
      for (final (index, member) in members.indexed.toList().reversed)
        LeaderboardPlace(
          key: ValueKey(member.userId),
          groupId: groupId,
          member: member,
          index: index,
          layout: layout,
          isYou: member.userId == uid,
          hasNudges: hasNudges,
          onTap: () => onOpen(member),
        ),
    ],
  );
}

// the podium and its rows keep the same places while they are loading
class BoardRoom extends StatelessWidget {
  const BoardRoom({super.key, required this.members, required this.builder});

  final int members;
  final List<Widget> Function(BuildContext context, SpotLayout layout) builder;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: _maximumTextScale,
    child: LayoutBuilder(
      builder: (context, box) {
        final layout = SpotLayout(
          width: box.maxWidth,
          textScale: MediaQuery.textScalerOf(context).scale(15) / 15,
        );
        return SizedBox(
          height: layout.heightFor(members),
          child: Stack(
            clipBehavior: Clip.none,
            children: builder(context, layout),
          ),
        );
      },
    ),
  );
}
