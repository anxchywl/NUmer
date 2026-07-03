import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

const _period = Duration(milliseconds: 1600);
const _delay = Duration(milliseconds: 300);

// weight in percent of the period, then rise, width and height at its end
const _frames = [
  (7.0, 0.0, 1.04, 0.95),
  (10.0, -6.0, 0.97, 1.03),
  (10.0, 0.0, 1.03, 0.97),
  (7.0, 0.0, 0.99, 1.01),
  (8.0, 0.0, 1.0, 1.0),
  (58.0, 0.0, 1.0, 1.0),
];

Animatable<double> _track(
  double start,
  double Function((double, double, double, double)) pick,
) {
  var from = start;
  return TweenSequence([
    for (final frame in _frames)
      TweenSequenceItem(
        tween: Tween(
          begin: from,
          end: from = pick(frame),
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: frame.$1,
      ),
  ]);
}

final _rise = _track(0, (frame) => frame.$2);
final _width = _track(1, (frame) => frame.$3);
final _height = _track(1, (frame) => frame.$4);

// a small jump again and again, it says that this is what to touch
class HomeHop extends StatefulWidget {
  const HomeHop({super.key, required this.isOn, required this.child});

  final bool isOn;
  final Widget child;

  @override
  State<HomeHop> createState() => _HomeHopState();
}

class _HomeHopState extends State<HomeHop> with TickerProviderStateMixin {
  late final _beat = AnimationController(vsync: this, duration: _period);
  late final _amount = AnimationController(
    vsync: this,
    duration: _delay,
    reverseDuration: NumerMotion.fast,
  );
  bool _isHopping = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(HomeHop old) {
    super.didUpdateWidget(old);
    _follow();
  }

  void _follow() {
    final hops = widget.isOn && !MediaQuery.disableAnimationsOf(context);
    if (hops == _isHopping) return;
    _isHopping = hops;
    if (hops) {
      _amount.forward().then((_) {
        if (mounted && _isHopping) _beat.repeat();
      });
      return;
    }
    // a hop that is cut short sinks back instead of jumping
    _amount.reverse().then((_) {
      if (mounted && !_isHopping) _beat.value = 0;
    });
  }

  @override
  void dispose() {
    _beat.dispose();
    _amount.dispose();
    super.dispose();
  }

  Matrix4 _transform() {
    final amount = _amount.value;
    return Matrix4.identity()
      ..translateByDouble(0, _rise.evaluate(_beat) * amount, 0, 1)
      ..scaleByDouble(
        1 + (_width.evaluate(_beat) - 1) * amount,
        1 + (_height.evaluate(_beat) - 1) * amount,
        1,
        1,
      );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_beat, _amount]),
    builder: (context, child) => Transform(
      alignment: Alignment.bottomCenter,
      transform: _transform(),
      child: child,
    ),
    child: widget.child,
  );
}
