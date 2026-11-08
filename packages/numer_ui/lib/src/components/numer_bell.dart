import 'dart:math';

import 'package:flutter/material.dart';

import '../feedback/numer_feedback.dart';
import 'numer_pressable.dart';

const double _target = 48;
const double _size = 24;
const Duration _ring = Duration(milliseconds: 620);
const double _swing = 0.28;

// swings when it is turned on, like a bell that was touched
class NumerBell extends StatefulWidget {
  const NumerBell({
    super.key,
    required this.isOn,
    required this.label,
    required this.onChanged,
  });

  final bool isOn;
  final String label;

  // null while a change is being saved
  final ValueChanged<bool>? onChanged;

  @override
  State<NumerBell> createState() => _NumerBellState();
}

class _NumerBellState extends State<NumerBell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _swinging = AnimationController(
    vsync: this,
    duration: _ring,
  );

  @override
  void didUpdateWidget(NumerBell old) {
    super.didUpdateWidget(old);
    if (widget.isOn && !old.isOn && !MediaQuery.disableAnimationsOf(context)) {
      _swinging.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _swinging.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onChanged = widget.onChanged;
    return Tooltip(
      message: widget.label,
      excludeFromSemantics: true,
      child: NumerPressable(
        touch: NumerTouch.icon,
        onTap: onChanged == null ? null : () => onChanged(!widget.isOn),
        semanticLabel: widget.label,
        selected: widget.isOn,
        child: SizedBox.square(
          dimension: _target,
          child: RotationTransition(
            alignment: Alignment.topCenter,
            turns: _swinging.drive(_Swing()),
            child: Icon(
              widget.isOn
                  ? Icons.notifications_rounded
                  : Icons.notifications_none_rounded,
              size: _size,
              color: widget.isOn ? scheme.primary : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _Swing extends Animatable<double> {
  @override
  double transform(double t) => sin(t * 3 * pi) * (1 - t) * _swing / (2 * pi);
}
