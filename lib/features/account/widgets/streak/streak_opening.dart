import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/day_watch.dart';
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
    this.clock = DateTime.now,
    required this.child,
  });

  final StreakFlight flight;
  final String? uid;
  final DateTime Function() clock;
  final Widget child;

  @override
  State<StreakOpening> createState() => _StreakOpeningState();
}

class _StreakOpeningState extends State<StreakOpening>
    with DayWatch, SingleTickerProviderStateMixin {
  late final AnimationController _run;
  StreakStory? _story;
  Rect? _target;
  bool _isDecided = false;
  bool _isCovered = false;
  bool _mayMove = true;

  @override
  DateTime Function() get clock => widget.clock;

  @override
  void initState() {
    super.initState();
    _run = AnimationController.unbounded(vsync: this)..addListener(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mayMove = avatarsMove(context);
    if (_isDecided) return;
    final entrance = EntranceScope.maybeOf(context)?.value;
    if (entrance?.phase == EntrancePhase.waiting) {
      _isCovered = true;
      return;
    }
    _isDecided = true;
    // someone new has just seen the long picture
    if (entrance?.firstRun ?? false) return;
    _begin(afterLaunch: _isCovered);
  }

  @override
  void onNewDay() {
    context.read<AppState>().refreshDay();
    if (_isDecided) setState(() => _begin(afterLaunch: false));
  }

  void _begin({required bool afterLaunch}) {
    final days = context.read<StreakDays?>();
    final uid = widget.uid;
    final count = context.read<AppState>().streakCount;
    if (days == null || uid == null || count == 0 || _story != null) return;
    final today = clock();
    if (days.wasShown(uid, today)) return;
    final isInFront = ModalRoute.isCurrentOf(context) ?? true;
    if (!isInFront || !_mayMove) return;
    final story = StreakStory(
      count: count,
      before: days.lastCount(uid),
      hasToday: context.read<AppState>().hasStudyToday,
      isCovered: afterLaunch,
    );
    unawaited(days.remember(uid, today, count));
    _story = story;
    // the avatars listen, and they may be building right now
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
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
