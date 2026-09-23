import 'package:flutter/material.dart';

import '../tokens/numer_spring.dart';

// follows its value with a spring, or at once with reduce motion on
class NumerSpringValue extends StatefulWidget {
  const NumerSpringValue({
    super.key,
    required this.value,
    required this.builder,
    this.spring = NumerSpring.settle,
  });

  final double value;
  final Widget Function(BuildContext context, double value) builder;
  final NumerSpring spring;

  @override
  State<NumerSpringValue> createState() => _SpringValueState();
}

class _SpringValueState extends State<NumerSpringValue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _value = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(NumerSpringValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _value.value = widget.value;
    } else {
      _value.springTo(widget.value, widget.spring, velocity: _value.velocity);
    }
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _value,
    builder: (context, _) => widget.builder(context, _value.value),
  );
}
