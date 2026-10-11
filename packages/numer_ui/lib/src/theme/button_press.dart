import 'package:flutter/material.dart';

import '../components/numer_pressable.dart';
import '../tokens/numer_motion.dart';
import '../tokens/numer_radius.dart';
import '../tokens/numer_spring.dart';

// the press of NumerPressable for the buttons of the theme
class ButtonPress extends StatefulWidget {
  const ButtonPress({
    super.key,
    required this.isDown,
    required this.child,
    this.fill,
  });

  final bool isDown;
  final Color? fill;
  final Widget child;

  @override
  State<ButtonPress> createState() => _ButtonPressState();
}

class _ButtonPressState extends State<ButtonPress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressed;

  @override
  void initState() {
    super.initState();
    _pressed = AnimationController.unbounded(vsync: this, value: 0);
  }

  @override
  void didUpdateWidget(ButtonPress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDown == widget.isDown) return;
    _pressed.springTo(
      widget.isDown ? 1 : 0,
      widget.isDown ? NumerSpring.press : NumerSpring.pop,
      velocity: _pressed.velocity,
    );
  }

  @override
  void dispose() {
    _pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const style = NumerPressStyle.control;
    final isStill = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _pressed,
      builder: (context, child) {
        final t = _pressed.value;
        return FadeTransition(
          opacity: AlwaysStoppedAnimation(
            (1 - (1 - style.opacity) * t).clamp(0.0, 1.0),
          ),
          child: Transform.scale(
            scale: isStill ? 1 : 1 - (1 - style.scale) * t,
            child: child,
          ),
        );
      },
      child: AnimatedContainer(
        duration: NumerMotion.of(context, NumerMotion.slow),
        decoration: BoxDecoration(
          color: widget.fill,
          borderRadius: BorderRadius.circular(NumerRadius.full),
        ),
        child: widget.child,
      ),
    );
  }
}
