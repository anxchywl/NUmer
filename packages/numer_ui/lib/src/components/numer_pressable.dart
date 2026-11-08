import 'package:flutter/material.dart';

import '../feedback/numer_feedback.dart';
import '../tokens/numer_spring.dart';

enum NumerPressStyle {
  tile(0.98, 1, NumerTouch.card),
  control(0.96, 0.82, NumerTouch.tap);

  const NumerPressStyle(this.scale, this.opacity, this.touch);

  final double scale;
  final double opacity;
  final NumerTouch touch;
}

// shrinks a little under the finger and springs back, never tints the background
class NumerPressable extends StatefulWidget {
  const NumerPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.style = NumerPressStyle.control,
    this.touch,
    this.semanticLabel,
    this.selected,
    this.behavior = HitTestBehavior.opaque,
  });

  final VoidCallback? onTap;
  final Widget child;
  final NumerPressStyle style;

  // what it answers with, null for that of its style
  final NumerTouch? touch;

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
  bool _innerHeld = false;
  _NumerPressableState? _outer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _outer = context.getInheritedWidgetOfExactType<_PressScope>()?.state;
  }

  @override
  void dispose() {
    _outer?._hold(false);
    _pressed.dispose();
    super.dispose();
  }

  // a held control reacts alone, the tile around it stays still
  void _hold(bool held) {
    _innerHeld = held;
    _outer?._hold(held);
  }

  void _set(bool down) {
    _outer?._hold(down);
    if (down && _innerHeld) return;
    _pressed.springTo(
      down ? 1 : 0,
      down ? NumerSpring.press : NumerSpring.pop,
      velocity: _pressed.velocity,
    );
  }

  void _tap() {
    NumerFeedback.play(widget.touch ?? widget.style.touch);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap == null ? null : _tap;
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
              child: _PressScope(state: this, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

class _PressScope extends InheritedWidget {
  const _PressScope({required this.state, required super.child});

  final _NumerPressableState state;

  @override
  bool updateShouldNotify(_PressScope oldWidget) => false;
}
