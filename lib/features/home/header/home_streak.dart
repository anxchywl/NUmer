import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../faces/parts/face_ring.dart';
import 'home_header_layout.dart';
import 'home_streak_entrance.dart';

const _ring = 40.0;
const _stroke = 2.0;
const _edge = 2.0;

// how far the badge hangs below the ring, so the line runs into its middle
const _drop = 6.0;
const _smallest = 0.8;
const _fill = Duration(milliseconds: 500);

class HomeStreakData {
  const HomeStreakData({
    required this.count,
    required this.hasToday,
    required this.today,
  });

  final int count;
  final bool hasToday;
  final DateTime today;
}

// a ring around the avatar with the count, coloured once today counts
class HomeStreak extends StatelessWidget {
  const HomeStreak({
    super.key,
    required this.data,
    required this.presence,
    this.shown = HomeStreakShown.all,
    required this.child,
  });

  final HomeStreakData data;

  // how much of it is there, from 0 to 1
  final double presence;
  final HomeStreakShown shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _ring,
    child: Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (presence > 0) _shown(_arc(context)),
        child,
        if (presence > 0)
          Positioned(bottom: -_drop, child: _shown(_badge(context))),
      ],
    ),
  );

  Widget _shown(Widget part) => FadeTransition(
    opacity: AlwaysStoppedAnimation(presence),
    child: Transform.scale(scale: mix(_smallest, 1, presence), child: part),
  );

  Widget _arc(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: data.hasToday ? 1 : 0),
      duration: NumerMotion.of(context, _fill),
      curve: NumerMotion.enter,
      builder: (context, filled, _) => FaceRing(
        size: _ring,
        stroke: _stroke,
        track: scheme.surfaceContainerHighest,
        arcs: [if (filled > 0) RingArc(0, filled, scheme.primary)],
      ),
    );
  }

  Widget _badge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = context.text.micro.copyWith(
      color: data.hasToday ? scheme.onPrimary : scheme.onSurfaceVariant,
    );
    return AnimatedContainer(
      duration: NumerMotion.of(context, NumerMotion.base),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: ShapeDecoration(
        color: data.hasToday ? scheme.primary : scheme.surfaceContainerHighest,
        shape: StadiumBorder(
          side: BorderSide(
            color: scheme.surface,
            width: _edge,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
      ),
      child: SizedBox(
        width: homeTextWidth(context, '${data.count}', style),
        child: Text(
          '${shown.count(data.count)}',
          maxLines: 1,
          textAlign: TextAlign.center,
          style: style,
        ),
      ),
    );
  }
}
