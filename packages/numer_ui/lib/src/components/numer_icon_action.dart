import 'package:flutter/material.dart';

import '../feedback/numer_feedback.dart';
import 'numer_pressable.dart';

const double _target = 48;

// an icon button without the ink, it reacts by scale like every other control
class NumerIconAction extends StatelessWidget {
  const NumerIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: NumerPressable(
        touch: NumerTouch.icon,
        onTap: onPressed,
        semanticLabel: tooltip,
        child: SizedBox.square(
          dimension: _target,
          child: IconTheme.merge(
            data: IconThemeData(
              size: 24,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}
