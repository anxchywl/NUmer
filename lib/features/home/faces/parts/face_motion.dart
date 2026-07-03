import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// springs a number to each new value, and jumps with reduce motion
class FaceSpring extends StatefulWidget {
  const FaceSpring({
    super.key,
    required this.value,
    required this.builder,
    this.from = 0,
  });

  final double value;
  final double from;
  final Widget Function(BuildContext context, double value) builder;

  @override
  State<FaceSpring> createState() => _FaceSpringState();
}

class _FaceSpringState extends State<FaceSpring>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController.unbounded(
    vsync: this,
    value: widget.from,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _go();
  }

  @override
  void didUpdateWidget(FaceSpring oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _go();
  }

  void _go() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _shown.value = widget.value;
    } else {
      _shown.springTo(
        widget.value,
        NumerSpring.sheet,
        velocity: _shown.velocity,
      );
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _shown,
    builder: (context, _) => widget.builder(context, _shown.value),
  );
}
