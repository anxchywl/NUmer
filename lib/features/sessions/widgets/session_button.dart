import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const double _height = 48;
const double _iconSize = 20;
const double _softFill = 0.08;
const double _disabled = 0.4;

// a pill of the timer card, null onTap draws it faded
class SessionButton extends StatelessWidget {
  const SessionButton({
    super.key,
    required this.label,
    this.icon,
    this.solid = true,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool solid;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = solid ? scheme.onPrimaryContainer : scheme.onSurface;
    return NumerPressable(
      touch: NumerTouch.button,
      onTap: onTap,
      child: AnimatedOpacity(
        duration: NumerMotion.fast,
        opacity: onTap == null ? _disabled : 1,
        child: Container(
          height: _height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
          decoration: BoxDecoration(
            color: solid
                ? scheme.primaryContainer
                : scheme.onSurface.withValues(alpha: _softFill),
            borderRadius: BorderRadius.circular(NumerRadius.full),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              spacing: NumerSpace.sm,
              children: [
                if (icon != null) Icon(icon, size: _iconSize, color: color),
                Text(
                  label,
                  style: context.text.itemStrong.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
