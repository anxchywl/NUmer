import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/launch/entrance.dart';

import 'studied_days.dart';

const _total = Duration(milliseconds: 1200);
const _countDelay = 0.2;
const _countTime = 0.9;
const _dotDelay = 0.3;
const _dotStep = 0.09;

// how far the count and the day dots are, in seconds since home appeared
class HomeStreakShown {
  const HomeStreakShown(this.seconds);

  static const all = HomeStreakShown(double.infinity);

  final double seconds;

  int count(int target) {
    final t = ((seconds - _countDelay) / _countTime).clamp(0.0, 1.0);
    return (target * NumerMotion.enter.transform(t)).round();
  }

  // the oldest day fills first
  double dot(int back) {
    final at = seconds - _dotDelay - _dotStep * (studiedDaysShown - 1 - back);
    if (at <= 0) return 0;
    if (seconds * 1000 >= _total.inMilliseconds) return 1;
    return NumerSpring.release.simulate(0, 1).x(at);
  }
}

// plays once, when the first run hands over to home
class HomeStreakEntrance extends StatefulWidget {
  const HomeStreakEntrance({super.key, required this.builder});

  final Widget Function(BuildContext context, HomeStreakShown shown) builder;

  @override
  State<HomeStreakEntrance> createState() => _HomeStreakEntranceState();
}

class _HomeStreakEntranceState extends State<HomeStreakEntrance>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: _total,
    value: 1,
  );
  EntrancePhase? _phase;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = EntranceScope.maybeOf(context)?.value;
    if (next == null || next.phase == _phase) return;
    final waited = _phase == EntrancePhase.waiting;
    _phase = next.phase;
    final counts = next.firstRun && !next.reduced;
    if (next.phase == EntrancePhase.waiting) {
      _clock.value = counts ? 0 : 1;
    } else if (next.phase == EntrancePhase.playing && waited && counts) {
      _clock.forward(from: 0);
    } else if (!_clock.isAnimating) {
      _clock.value = 1;
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _clock,
    builder: (context, _) => widget.builder(
      context,
      _clock.isCompleted
          ? HomeStreakShown.all
          : HomeStreakShown(_clock.value * _total.inMilliseconds / 1000),
    ),
  );
}
