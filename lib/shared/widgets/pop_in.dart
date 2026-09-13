import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _from = 0.7;

// grows into its place once, and stands there at once with reduce motion
class PopIn extends StatefulWidget {
  const PopIn({
    super.key,
    this.delay = Duration.zero,
    this.isReady = true,
    required this.child,
  });

  final Duration delay;

  // it waits unseen until then
  final bool isReady;
  final Widget child;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final _shown = AnimationController.unbounded(vsync: this);
  // the spring goes a little past the end
  late final _opacity = _shown.drive(
    Animatable<double>.fromCallback((shown) => shown.clamp(0, 1)),
  );
  late final _scale = _shown.drive(Tween(begin: _from, end: 1.0));
  Timer? _wait;
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(PopIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    _start();
  }

  void _start() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _wait?.cancel();
      _hasStarted = true;
      _shown.value = 1;
      return;
    }
    if (_hasStarted || !widget.isReady) return;
    _hasStarted = true;
    _wait = Timer(widget.delay, () => _shown.springTo(1, NumerSpring.pop));
  }

  @override
  void dispose() {
    _wait?.cancel();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacity,
    child: ScaleTransition(scale: _scale, child: widget.child),
  );
}
