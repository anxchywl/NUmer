import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const double _target = 48;
const double _size = 32;
const double _iconSize = 18;
const double _disabled = 0.4;

// the round plus or minus beside a value
class StepButton extends StatelessWidget {
  const StepButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NumerPressable(
      touch: NumerTouch.icon,
      onTap: onTap,
      semanticLabel: label,
      child: SizedBox.square(
        dimension: _target,
        child: Center(
          child: AnimatedOpacity(
            duration: NumerMotion.fast,
            opacity: onTap == null ? _disabled : 1,
            child: Container(
              width: _size,
              height: _size,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: _iconSize, color: scheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}
