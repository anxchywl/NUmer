import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/launch/entrance.dart';

const _headerTime = Duration(milliseconds: 280);
const _quickTime = Duration(milliseconds: 320);
const _quickStep = Duration(milliseconds: 35);
const _firstRunTime = Duration(milliseconds: 750);
const _firstRunStep = Duration(milliseconds: 90);
const _firstRunBarDelay = Duration(milliseconds: 400);
const _headerRise = 8.0;

enum _Part { header, tile, bar }

// one piece of a page, hidden until the launch picture hands over
class EntranceReveal extends StatefulWidget {
  const EntranceReveal.header({super.key, required this.child})
    : _part = _Part.header,
      order = 0,
      outlineRadius = null,
      outlineMargin = EdgeInsets.zero;

  const EntranceReveal.tile({
    super.key,
    required this.order,
    this.outlineRadius,
    required this.child,
  }) : _part = _Part.tile,
       outlineMargin = EdgeInsets.zero;

  const EntranceReveal.bar({
    super.key,
    this.outlineRadius,
    this.outlineMargin = EdgeInsets.zero,
    required this.child,
  }) : _part = _Part.bar,
       order = 0;

  final _Part _part;
  final int order;
  // with a radius the lines of the launch picture end on this piece's outline
  final double? outlineRadius;
  // room the child keeps around the shape that is seen
  final EdgeInsets outlineMargin;
  final Widget child;

  @override
  State<EntranceReveal> createState() => _EntranceRevealState();
}

class _EntranceRevealState extends State<EntranceReveal>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController(vsync: this, value: 1);
  CurvedAnimation? _curve;
  EntranceController? _entrance;
  EntrancePhase? _phase;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final entrance = EntranceScope.maybeOf(context);
    if (entrance != _entrance) {
      _entrance?.removePiece(this);
      _entrance = entrance?..addPiece(this, _outline);
    }
    final next = entrance?.value;
    if (next == null || next.phase == _phase) return;
    final hidden = _phase == EntrancePhase.waiting;
    _phase = next.phase;
    if (next.phase == EntrancePhase.waiting) {
      _shown.value = 0;
    } else if (next.phase == EntrancePhase.playing && hidden) {
      _play(next);
    } else if (!_shown.isAnimating) {
      _shown.value = 1;
    }
  }

  @override
  void dispose() {
    _entrance?.removePiece(this);
    _curve?.dispose();
    _shown.dispose();
    super.dispose();
  }

  RRect? _outline() {
    final radius = widget.outlineRadius;
    final box = context.findRenderObject();
    if (radius == null || box is! RenderBox || !box.hasSize) return null;
    final toScreen = box.getTransformTo(null);
    return RRect.fromRectAndRadius(
      MatrixUtils.transformRect(
        toScreen,
        widget.outlineMargin.deflateRect(Offset.zero & box.size),
      ),
      Radius.circular(radius * toScreen.getMaxScaleOnAxis()),
    );
  }

  (Duration, Duration) _timing(Entrance entrance) {
    if (entrance.reduced) return (Duration.zero, NumerMotion.base);
    if (widget._part == _Part.header) return (Duration.zero, _headerTime);
    final isBar = widget._part == _Part.bar;
    if (entrance.firstRun) {
      return (
        isBar ? _firstRunBarDelay : _firstRunStep * widget.order,
        _firstRunTime,
      );
    }
    return (isBar ? Duration.zero : _quickStep * widget.order, _quickTime);
  }

  void _play(Entrance entrance) {
    final (delay, time) = _timing(entrance);
    final total = delay + time;
    _curve?.dispose();
    _curve = CurvedAnimation(
      parent: _shown,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: NumerMotion.enter,
      ),
    );
    _shown
      ..duration = total
      ..forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final shown = _curve ?? _shown;
    final faded = FadeTransition(
      opacity: shown,
      alwaysIncludeSemantics: true,
      child: widget.child,
    );
    final rises =
        widget._part == _Part.header && _entrance?.value.reduced != true;
    if (!rises) return faded;
    return AnimatedBuilder(
      animation: shown,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _headerRise * (1 - shown.value)),
        child: child,
      ),
      child: faded,
    );
  }
}
