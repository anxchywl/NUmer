import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/launch/entrance.dart';

import '../../data/streak_days.dart';
import '../../monster/monster_avatar.dart';
import '../own_avatar.dart';
import 'streak_flight.dart';
import 'streak_scene.dart';

// plays the streak over the page on the first start of a day
class StreakOpening extends StatefulWidget {
  const StreakOpening({
    super.key,
    required this.flight,
    required this.uid,
    required this.day,
    required this.child,
  });

  final StreakFlight flight;
  final String? uid;
  final DateTime? day;
  final Widget child;

  @override
  State<StreakOpening> createState() => _StreakOpeningState();
}

class _StreakOpeningState extends State<StreakOpening>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run;
  StreakStory? _story;
  Rect? _target;
  bool _isCovered = false;

  @override
  void initState() {
    super.initState();
    _run = AnimationController.unbounded(vsync: this)..addListener(_tick);
  }

  void _begin() {
    final mayMove = avatarsMove(context);
    final entrance = EntranceScope.maybeOf(context)?.value;
    final isInFront = ModalRoute.isCurrentOf(context) ?? true;
    if (entrance?.phase == EntrancePhase.waiting) {
      _isCovered = true;
      return;
    }
    // someone new meets the tour of the app first
    if (entrance?.firstRun ?? false) return;
    final days = context.read<StreakDays?>();
    final uid = widget.uid;
    final today = widget.day;
    final count = context.read<AppState>().streakCount;
    if (days == null ||
        uid == null ||
        today == null ||
        count == 0 ||
        _story != null ||
        !isInFront ||
        !mayMove) {
      return;
    }
    if (days.wasShown(uid, today)) return;
    final story = StreakStory(
      count: count,
      isCovered: _isCovered && entrance?.phase == EntrancePhase.playing,
    );
    _isCovered = false;
    _story = story;
    // the avatars listen, and they may be building right now
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(days.remember(uid, today));
      widget.flight.start();
      _run
        ..value = 0
        ..animateTo(
          story.end,
          duration: Duration(
            microseconds: (story.end * Duration.microsecondsPerSecond).round(),
          ),
        ).whenComplete(_finish);
    });
  }

  // between two frames, while the page has its place
  void _tick() {
    _target = widget.flight.target;
    widget.flight.seconds.value = _run.value;
  }

  void _finish() {
    if (!mounted || _story == null) return;
    widget.flight.land();
    setState(() => _story = null);
  }

  // a tap sends the stars on their way at once
  void _skip() {
    final story = _story;
    if (story == null || _run.value >= story.leaves) return;
    final left = story.end - story.leaves;
    _run
      ..value = story.leaves
      ..animateTo(
        story.end,
        duration: Duration(
          microseconds: (left * Duration.microsecondsPerSecond).round(),
        ),
      ).whenComplete(_finish);
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _begin();
    final story = _story;
    return StreakFlightScope(
      flight: widget.flight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (story != null)
            ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _skip,
                child: AnimatedBuilder(
                  animation: _run,
                  builder: (context, _) => StreakScene(
                    story: story,
                    at: _run.value,
                    seconds: widget.flight.seconds,
                    target: _target,
                    avatar: const OwnAvatar(size: streakAvatarBase),
                    label: AppLocalizations.of(
                      context,
                    )!.homeDayStreak(story.count),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
