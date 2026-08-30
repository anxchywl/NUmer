import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _duration = Duration(milliseconds: 420);

// the first side is gone here and the second one starts to come
const _swap = 0.45;
const _rise = 28.0;
const _edge = 20.0;
const _flick = 300.0;

// one page with two sides, the one fades away before the other rises
class PageTurn extends ChangeNotifier {
  PageTurn({required TickerProvider vsync})
    : _motion = AnimationController(vsync: vsync, duration: _duration) {
    _motion
      ..addListener(_moved)
      ..addStatusListener((_) => notifyListeners());
  }

  final AnimationController _motion;

  // runs while neither side can be seen
  VoidCallback? onSwap;
  bool _isSecond = false;
  bool _wasSwapped = false;

  // the side it stands on or goes to
  bool get isSecond => _isSecond;
  bool get hasSecond => _isSecond || !_motion.isDismissed;
  Animation<double> get motion => _motion;

  bool shows({required bool second}) => (_motion.value >= _swap) == second;

  double get opacity {
    final at = _motion.value;
    return at < _swap ? 1 - at / _swap : (at - _swap) / (1 - _swap);
  }

  void show({required bool second, required bool isAnimated}) {
    _isSecond = second;
    if (!isAnimated) {
      _motion.value = second ? 1 : 0;
    } else {
      second ? _motion.forward() : _motion.reverse();
    }
    notifyListeners();
  }

  void drag(double part) => _motion.value -= part;

  void release(double velocity) => show(
    second: velocity < _flick && _motion.value >= _swap,
    isAnimated: true,
  );

  void _moved() {
    final isSwapped = shows(second: true);
    if (isSwapped == _wasSwapped) return;
    _wasSwapped = isSwapped;
    onSwap?.call();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }
}

// stays in the tree while it is away, so it comes back as it was
class TurningSliver extends StatelessWidget {
  const TurningSliver({
    super.key,
    required this.turn,
    required this.sliver,
    this.isSecond = false,
  });

  final PageTurn turn;
  final Widget sliver;
  final bool isSecond;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: turn.motion,
    child: sliver,
    builder: (context, child) {
      final shown = NumerMotion.enter.transform(turn.opacity.clamp(0, 1));
      return SliverOffstage(
        offstage: !turn.shows(second: isSecond),
        sliver: SliverOpacity(
          opacity: shown,
          sliver: SliverPadding(
            padding: EdgeInsets.only(top: _rise * (1 - shown)),
            sliver: child,
          ),
        ),
      );
    },
  );
}

// the swipe from the edge turns the page back before it closes it
class PageTurnEdge extends StatelessWidget {
  const PageTurnEdge({super.key, required this.turn, required this.child});

  final PageTurn turn;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      if (turn.isSecond)
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: _edge,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onHorizontalDragUpdate: (details) => turn.drag(
              details.primaryDelta! / MediaQuery.sizeOf(context).width,
            ),
            onHorizontalDragEnd: (details) =>
                turn.release(details.primaryVelocity!),
            onHorizontalDragCancel: () => turn.release(0),
          ),
        ),
    ],
  );
}

// the action of one side turns into that of the other
class TurningAction extends StatelessWidget {
  const TurningAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, _duration),
    switchInCurve: NumerMotion.enter,
    switchOutCurve: NumerMotion.exit,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: RotationTransition(
        turns: Tween<double>(begin: -0.25, end: 0).animate(animation),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.6, end: 1).animate(animation),
          child: child,
        ),
      ),
    ),
    child: child,
  );
}
