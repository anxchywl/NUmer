import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'streak_badge.dart';
import 'streak_figure.dart';
import 'streak_level.dart';
import 'streak_sky.dart';

const _large = 4.5;
const _middle = 0.45;
const _flies = 0.62;
const streakAvatarBase = 32.0;

double _part(double at, double from, double time) =>
    ((at - from) / time).clamp(0.0, 1.0);

// what one opening shows and when, in seconds
class StreakStory {
  StreakStory({
    required this.count,
    required int? before,
    required this.hasToday,
    required this.isCovered,
  }) : before = before != null && before <= count ? before : count - 1;

  final int count;

  // the number it turns over from, the last one that was shown
  final int before;
  final bool hasToday;

  // the launch picture still fades above it
  final bool isCovered;

  int get level => streakLevelOf(count);
  int get _levelBefore => streakLevelOf(before);
  bool get isLevelUp => _levelBefore < level && before > 0;

  double get _start => isCovered ? 0.3 : 0.15;
  double get grows => _start + 0.95;
  double get leaves => _start + (isLevelUp ? 2.0 : 1.3);
  double get end => leaves + _flies;

  double cover(double at) {
    final comes = isCovered ? 1.0 : _part(at, 0, 0.2);
    return comes *
        (1 - Curves.easeInOut.transform(_part(at, leaves + 0.1, 0.5)));
  }

  double shown(double at) =>
      Curves.easeOutBack.transform(_part(at, _start, 0.55));

  double filled(double at) =>
      Curves.easeInOutCubic.transform(_part(at, _start, 0.8));

  // pieces come one after another, a new one waits for its own moment
  double levelAt(double at) {
    final usual = isLevelUp ? _levelBefore : level;
    final first = usual * Curves.easeOut.transform(_part(at, _start, 0.8));
    if (!isLevelUp) return first;
    return first +
        (level - usual) * Curves.easeOutCubic.transform(_part(at, grows, 0.7));
  }

  double turned(double at) => before == count
      ? 1
      : Curves.easeInOutCubic.transform(_part(at, _start + 0.35, 0.5));

  double flown(double at) =>
      Curves.easeInOutCubic.transform(_part(at, leaves, _flies));

  // the badge has its shape from the start and only the new piece grows
  double badgeLevelAt(double at) =>
      max((isLevelUp ? _levelBefore : level).toDouble(), levelAt(at));

  double badge(double at) =>
      1 + 0.3 * sin(pi * (isLevelUp ? _part(at, grows, 0.6) : 0));

  double burst(double at) => isLevelUp ? _part(at, grows, 0.9) : 0;
}

// the count in the middle of the screen, then on its way to the avatar
class StreakScene extends StatelessWidget {
  const StreakScene({
    super.key,
    required this.story,
    required this.at,
    required this.seconds,
    required this.target,
    required this.label,
    required this.avatar,
  });

  final StreakStory story;
  final double at;
  final ValueListenable<double> seconds;

  // none when no avatar is in sight
  final Rect? target;
  final String label;

  // as large as the smallest avatar, the scene scales it
  final Widget avatar;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      final middle = Offset(size.width / 2, size.height * _middle);
      final target = this.target;
      final flown = story.flown(at);
      final arc = Offset(0, -34 * sin(flown * pi));
      final centre =
          Offset.lerp(middle, target?.center ?? middle, flown)! + arc;
      final landing = target == null ? _large : target.width / streakAvatarBase;
      final scale = _large + (landing - _large) * flown;
      final quiet = 1 - _part(flown, 0, 0.45);
      // without an avatar in sight it leaves where it stands
      final light = target == null ? 1 - flown : 1.0;
      return Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: story.cover(at)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: middle.dy + 36 * _large,
            child: _faded(
              quiet * _part(at, story.grows - 0.5, 0.35),
              Text(
                label,
                textAlign: TextAlign.center,
                style: context.text.item,
              ),
            ),
          ),
          Positioned(
            left: centre.dx - streakAvatarBase / 2,
            top: centre.dy - streakAvatarBase / 2,
            child: Transform.scale(
              scale: scale,
              child: _figure(context, flown, light),
            ),
          ),
        ],
      );
    },
  );

  Widget _faded(double shown, Widget child) =>
      FadeTransition(opacity: AlwaysStoppedAnimation(shown), child: child);

  Widget _figure(BuildContext context, double flown, double light) {
    // it takes the state of the day on its way down
    final filled = story.filled(at) * (story.hasToday ? 1.0 : 1 - flown);
    final shown = story.shown(at).clamp(0.0, 1.0) * light;
    return StreakFigure(
      size: streakAvatarBase,
      seconds: seconds,
      level: story.levelAt(at),
      filled: filled,
      shown: shown,
      badgeScale: story.badge(at),
      badge: StreakBadge(
        count: story.count,
        before: story.before,
        turned: story.turned(at),
        level: story.badgeLevelAt(at),
        filled: filled,
      ),
      child: CustomPaint(
        painter: _BurstPainter(story.burst(at), StreakColors.of(context)),
        child: _faded(shown, avatar),
      ),
    );
  }
}

// a new level sends a few sparks outwards
class _BurstPainter extends CustomPainter {
  const _BurstPainter(this.passed, this.colors);

  final double passed;
  final StreakColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (passed <= 0 || passed >= 1) return;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);
    final reach = Curves.easeOutCubic.transform(passed);
    for (var i = 0; i < 14; i++) {
      final at = Offset.fromDirection(
        i / 14 * 2 * pi + 0.2,
        22 + 18 * reach * (1 + 0.25 * (i % 3)),
      );
      canvas.drawCircle(
        at,
        0.8 * (1 - passed),
        Paint()..color = i % 3 == 0 ? colors.gold : colors.star,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BurstPainter old) =>
      old.passed != passed || old.colors != colors;
}
