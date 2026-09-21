import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';

import '../../monster/monster_avatar.dart';
import 'streak_badge.dart';
import 'streak_figure.dart';
import 'streak_flight.dart';

const _frame = Duration(milliseconds: 33);
const _arrives = Duration(milliseconds: 500);
const _lands = Duration(milliseconds: 450);
const _grows = Duration(milliseconds: 900);

// a moment in which the still stars stand well
const _still = 0.6;

// the user's own avatar with the streak flying around it
class StreakAvatar extends StatefulWidget {
  const StreakAvatar({super.key, required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  State<StreakAvatar> createState() => _StreakAvatarState();
}

class _StreakAvatarState extends State<StreakAvatar>
    with TickerProviderStateMixin
    implements StreakTarget {
  final _seconds = ValueNotifier<double>(_still);
  late final Ticker _ticker;
  late final AnimationController _presence;
  late final AnimationController _landing;
  StreakFlight? _flight;
  Duration _drawnAt = Duration.zero;
  double _from = _still;
  bool _isInFront = true;
  bool _wasFlying = false;
  bool _moves = false;
  bool _isReduced = false;
  bool? _wanted;
  int _count = 0;

  // a streak that ended leaves with its last number
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _presence = AnimationController(vsync: this, duration: _arrives);
    _landing = AnimationController(vsync: this, duration: _lands, value: 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isInFront = TickerMode.of(context);
    _isReduced = MediaQuery.disableAnimationsOf(context);
    _moves = avatarsMove(context);
    _follow(StreakFlightScope.maybeOf(context));
    _count = Provider.of<AppState>(context).streakCount;
    if (_count > 0) _lastCount = _count;
    _showOrHide();
    _run();
  }

  @override
  void dispose() {
    _flight?.removeTarget(this);
    _ticker.dispose();
    _presence.dispose();
    _landing.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  RenderBox? get box =>
      mounted && _isInFront ? context.findRenderObject() as RenderBox? : null;

  void _follow(StreakFlight? flight) {
    if (flight != _flight) {
      _flight?.removeTarget(this);
      _flight = flight?..addTarget(this);
    }
    final isFlying = flight?.isPlaying ?? false;
    if (_wasFlying && !isFlying && _isInFront) {
      _ticker.stop();
      _from = _seconds.value = flight!.seconds.value;
      _landing.forward(from: 0);
    }
    _wasFlying = isFlying;
  }

  // a change waits until this page is in front, so it is not missed
  void _showOrHide() {
    final isFirst = _wanted == null;
    if (!isFirst && !_isInFront) return;
    final wanted = _count > 0;
    if (wanted == _wanted) return;
    _wanted = wanted;
    if (isFirst || _isReduced) {
      _presence.value = wanted ? 1 : 0;
    } else {
      wanted ? _presence.forward() : _presence.reverse();
    }
  }

  void _run() {
    final runs = _moves && _count > 0;
    if (runs == _ticker.isActive) return;
    if (!runs) return _ticker.stop();
    _from = _seconds.value;
    _drawnAt = Duration.zero;
    _ticker.start();
  }

  // half the frames are enough for slow stars
  void _tick(Duration elapsed) {
    if (elapsed - _drawnAt < _frame) return;
    _drawnAt = elapsed;
    _seconds.value =
        _from + elapsed.inMicroseconds / Duration.microsecondsPerSecond;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: context.read<AppState>().hasStudyToday ? 1 : 0),
    duration: NumerMotion.of(context, _arrives),
    curve: NumerMotion.enter,
    builder: (context, filled, child) => TweenAnimationBuilder<double>(
      tween: Tween(end: streakLevelAt(_lastCount)),
      duration: NumerMotion.of(context, _grows),
      curve: NumerMotion.enter,
      builder: (context, level, child) => AnimatedBuilder(
        animation: Listenable.merge([_presence, _landing]),
        builder: (context, child) => _figure(filled, level, child),
        child: child,
      ),
      child: child,
    ),
    child: widget.child,
  );

  Widget _figure(double filled, double level, Widget? child) {
    final landed = _landing.value;
    // the opening brings the avatar itself
    final isAway = (_flight?.isPlaying ?? false) && _isInFront;
    return StreakFigure(
      size: widget.size,
      seconds: _seconds,
      level: level,
      filled: filled,
      shown: isAway ? 0 : NumerMotion.enter.transform(_presence.value),
      bounce: 1 + 0.13 * sin(landed * pi) * (1 - landed),
      badge: StreakBadge(count: _lastCount, level: level, filled: filled),
      ripple: landed,
      child: isAway ? null : child,
    );
  }
}
