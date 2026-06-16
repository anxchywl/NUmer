import 'package:flutter/material.dart';

import '../tokens/numer_spring.dart';

enum NumerPressStyle {
  tile(0.98, 1),
  control(0.96, 0.82);

  const NumerPressStyle(this.scale, this.opacity);

  final double scale;
  final double opacity;
}

// shrinks a little under the finger and springs back, never tints the background
class NumerPressable extends StatefulWidget {
  const NumerPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.style = NumerPressStyle.control,
    this.semanticLabel,
    this.selected,
    this.behavior = HitTestBehavior.opaque,
  });

  final VoidCallback? onTap;
  final Widget child;
  final NumerPressStyle style;

  // replaces the labels of the child
  final String? semanticLabel;
  final bool? selected;
  final HitTestBehavior behavior;

  @override
  State<NumerPressable> createState() => _NumerPressableState();
}

class _NumerPressableState extends State<NumerPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressed = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  bool _focused = false;

  @override
  void dispose() {
    _pressed.dispose();
    super.dispose();
  }

  void _set(bool down) {
    _pressed.springTo(
      down ? 1 : 0,
      down ? NumerSpring.press : NumerSpring.pop,
      velocity: _pressed.velocity,
    );
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final style = widget.style;
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: onTap,
      child: FocusableActionDetector(
        enabled: onTap != null,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => onTap?.call(),
          ),
        },
        child: GestureDetector(
          behavior: widget.behavior,
          excludeFromSemantics: true,
          onTapDown: onTap == null ? null : (_) => _set(true),
          onTapUp: onTap == null ? null : (_) => _set(false),
          onTapCancel: onTap == null ? null : () => _set(false),
          onTap: onTap,
          child: AnimatedBuilder(
            animation: _pressed,
            builder: (context, child) {
              final t = _pressed.value;
              return FadeTransition(
                opacity: AlwaysStoppedAnimation(
                  (1 - (1 - style.opacity) * t).clamp(0.0, 1.0),
                ),
                child: Transform.scale(
                  scale: reduced ? 1 : 1 - (1 - style.scale) * t,
                  child: child,
                ),
              );
            },
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: _focused
                    ? Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      )
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
