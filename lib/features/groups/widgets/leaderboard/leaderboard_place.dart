import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import '../../models/group_statistics.dart';
import '../../nudge/member_nudge.dart';
import '../group_arrival.dart';
import 'member_avatar.dart';
import 'place_parts.dart';
import 'spot_layout.dart';
import 'studying_light.dart';
import 'studying_now.dart';

const _drawnAvatar = 100.0;
const _target = 48.0;

// the rest of a long board arrives together
const _pieces = 6;

// one member, who walks between the podium and the rows when the ranking changes
class LeaderboardPlace extends StatefulWidget {
  const LeaderboardPlace({
    super.key,
    required this.groupId,
    required this.member,
    required this.index,
    required this.layout,
    required this.isYou,
    required this.hasNudges,
    required this.onTap,
  });

  final String groupId;
  final MemberStudyData member;

  // 0 for the first place
  final int index;
  final SpotLayout layout;
  final bool isYou;
  final bool hasNudges;
  final VoidCallback onTap;

  @override
  State<LeaderboardPlace> createState() => _LeaderboardPlaceState();
}

class _LeaderboardPlaceState extends State<LeaderboardPlace>
    with SingleTickerProviderStateMixin {
  late final _moved = AnimationController.unbounded(vsync: this, value: 1);
  late Spot _from = _to;
  late Spot _to = widget.layout.spot(widget.index);

  Spot get _spot => Spot.lerp(_from, _to, _moved.value);

  bool get _isOnPodium => widget.index < podiumPlaces;

  @override
  void didUpdateWidget(LeaderboardPlace oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hasMoved = oldWidget.index != widget.index;
    if (!hasMoved && oldWidget.layout == widget.layout) return;
    final next = widget.layout.spot(widget.index);
    final jumps = !hasMoved || MediaQuery.disableAnimationsOf(context);
    _from = jumps ? next : _spot;
    _to = next;
    if (jumps) {
      _moved.value = 1;
    } else {
      _moved
        ..value = 0
        ..springTo(1, NumerSpring.settle);
    }
  }

  @override
  void dispose() {
    _moved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      StudyingNow(member: widget.member, builder: _place);

  Widget _place(BuildContext context, bool isStudying) {
    final l10n = AppLocalizations.of(context)!;
    final member = widget.member;
    final name = widget.isYou
        ? l10n.youMember
        : member.name.isEmpty
        ? l10n.memberFallbackName
        : member.name;
    final time = formatDuration(l10n, member.studyTimeSeconds);
    final label = [
      l10n.groupPlace(widget.index + 1),
      name,
      time,
      if (isStudying) l10n.groupStudyingNow,
    ].join(', ');
    // built once, only their places change on every frame
    final avatar = FittedBox(
      child: MemberAvatar(
        member: member,
        size: _drawnAvatar,
        isLive: _isOnPodium,
      ),
    );
    final row = PlaceRow(
      place: widget.index + 1,
      name: name,
      seconds: member.studyTimeSeconds,
      isYou: widget.isYou,
      isStacked: widget.layout.isStacked,
    );
    final caption = PlaceCaption(name: name, seconds: member.studyTimeSeconds);
    final light = isStudying ? const StudyingLight() : null;
    final finger = widget.isYou || !widget.hasNudges
        ? null
        : MemberNudge(
            groupId: widget.groupId,
            member: member,
            name: name,
            isStudying: isStudying,
            drawn: _isOnPodium ? 18 : 22,
          );
    return AnimatedBuilder(
      animation: _moved,
      builder: (context, _) {
        final spot = _spot;
        return Positioned.fromRect(
          rect: spot.box,
          child: ArrivalPiece(
            order: 2 + math.min(widget.index, _pieces),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              sortKey: OrdinalSortKey(widget.index.toDouble()),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: NumerPressable(
                      style: NumerPressStyle.tile,
                      semanticLabel: label,
                      onTap: widget.onTap,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: _figure(
                          spot,
                          row: row,
                          avatar: avatar,
                          caption: caption,
                          light: light,
                        ),
                      ),
                    ),
                  ),
                  if (finger != null) _finger(spot, finger),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _figure(
    Spot spot, {
    required Widget row,
    required Widget avatar,
    required Widget caption,
    required Widget? light,
  }) {
    final middle = spot.center - spot.box.topLeft;
    final layout = widget.layout;
    final podium = AlwaysStoppedAnimation(spot.podium);
    final isInRow = spot.podium < 1;
    final isRaised = spot.podium > 0;
    return [
      if (isInRow)
        Positioned(
          left: middle.dx - rowAvatarX,
          top: middle.dy - layout.rowHeight / 2,
          width: layout.width,
          height: layout.rowHeight,
          child: FadeTransition(opacity: ReverseAnimation(podium), child: row),
        ),
      if (isRaised && light != null)
        _circle(
          middle,
          spot.ring,
          FadeTransition(opacity: podium, child: light),
        ),
      if (isRaised) ...[
        _circle(middle, spot.ring, MedalRing(place: widget.index + 1)),
        _circle(
          middle,
          spot.radius + ringWidth / 2 * spot.podium,
          const PodiumGap(),
        ),
      ],
      // the key keeps the picture while the light around it comes and goes
      _circle(middle, spot.radius, avatar, key: const ValueKey('avatar')),
      if (isInRow && light != null)
        Positioned.fromRect(
          rect: Rect.fromCircle(
            center: middle + Offset(-spot.radius, spot.radius) * 0.7071,
            radius: StudyingDot.size / 2,
          ),
          child: FadeTransition(
            opacity: ReverseAnimation(podium),
            child: StudyingDot(isYou: widget.isYou),
          ),
        ),
      if (isRaised) ...[
        Positioned(
          left: middle.dx - layout.captionRoom / 2,
          top: middle.dy + spot.ring + 14,
          width: layout.captionRoom,
          child: FadeTransition(opacity: podium, child: caption),
        ),
        Positioned(
          left: middle.dx - PlaceBadge.width / 2,
          top: middle.dy + spot.ring - 11,
          child: FadeTransition(
            opacity: podium,
            child: PlaceBadge(place: widget.index + 1),
          ),
        ),
      ],
    ];
  }

  Widget _circle(Offset center, double radius, Widget child, {Key? key}) =>
      Positioned.fromRect(
        key: key,
        rect: Rect.fromCircle(center: center, radius: radius),
        child: child,
      );

  Widget _finger(Spot spot, Widget finger) => Positioned.fromRect(
    rect: Rect.fromCenter(
      center: spot.finger - spot.box.topLeft,
      width: _target,
      height: _target,
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (spot.podium > 0)
          FadeTransition(
            opacity: AlwaysStoppedAnimation(spot.podium),
            child: const FingerDisc(),
          ),
        finger,
      ],
    ),
  );
}
