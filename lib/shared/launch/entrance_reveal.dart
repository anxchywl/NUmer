import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/launch/entrance.dart';

const _headerTime = Duration(milliseconds: 450);
const _tileStarts = [55, 104, 140, 180, 220];
const _firstRunTime = Duration(milliseconds: 750);
const _firstRunStep = Duration(milliseconds: 90);
const _firstRunBarDelay = Duration(milliseconds: 400);
const _barDelay = Duration(milliseconds: 268);

enum _Part { header, tile, bar }

// one piece of a page, hidden until the launch picture hands over
class EntranceReveal extends StatefulWidget {
  const EntranceReveal.header({super.key, required this.child})
    : _part = _Part.header,
      order = 0;

  const EntranceReveal.tile({
    super.key,
    required this.order,
    required this.child,
  }) : _part = _Part.tile;

  const EntranceReveal.bar({super.key, required this.child})
    : _part = _Part.bar,
      order = 0;

  final _Part _part;
  final int order;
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
      _entrance = entrance?..addPiece(this);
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
    if (isBar) return (_barDelay, const Duration(milliseconds: 452));
    final order = widget.order.clamp(0, _tileStarts.length - 1);
    final delay = Duration(milliseconds: _tileStarts[order]);
    return (delay, Duration(milliseconds: 495 + 45 * order) - delay);
  }

  void _play(Entrance entrance) {
    final (delay, time) = _timing(entrance);
    final total = delay + time;
    _curve?.dispose();
    _curve = CurvedAnimation(
      parent: _shown,
      curve: Interval(delay.inMicroseconds / total.inMicroseconds, 1),
    );
    _shown
      ..duration = total
      ..forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final shown = _curve ?? _shown;
    final reduced = _entrance?.value.reduced ?? false;
    final faded = FadeTransition(
      opacity: shown.drive(
        CurveTween(curve: reduced ? NumerMotion.enter : const _RevealFade()),
      ),
      alwaysIncludeSemantics: true,
      child: widget.child,
    );
    if (reduced || _entrance == null) return faded;
    return _TideMotion(progress: shown, child: faded);
  }
}

// each tile keeps its transform instead of rebuilding a widget and matrix per tick
class _TideMotion extends SingleChildRenderObjectWidget {
  const _TideMotion({required this.progress, required super.child});

  final Animation<double> progress;

  @override
  _TideTransform createRenderObject(BuildContext context) =>
      _TideTransform(progress);

  @override
  void updateRenderObject(BuildContext context, _TideTransform renderObject) {
    renderObject.progress = progress;
  }
}

class _TideTransform extends RenderTransform {
  _TideTransform(this._progress) : super(transform: Matrix4.identity());

  Animation<double> _progress;

  set progress(Animation<double> next) {
    if (next == _progress) return;
    if (attached) _progress.removeListener(_move);
    _progress = next;
    if (attached) _progress.addListener(_move);
    _move();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_move);
    _move();
  }

  @override
  void detach() {
    _progress.removeListener(_move);
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    _move();
  }

  void _move() {
    if (!hasSize) return;
    final t = 1 - _progress.value;
    final left = t * t * t;
    final inset = 0.045 * left / 2;
    setIdentity();
    if (left == 0) return;
    translate(size.width * inset, size.height * inset - 44 * left);
    scale(1 - 2 * inset, 1 - 2 * inset, 1);
  }
}

class _RevealFade extends Curve {
  const _RevealFade();

  @override
  double transformInternal(double t) {
    final u = (1.48 * t).clamp(0.0, 1.0);
    return u * u * (3 - 2 * u);
  }
}
