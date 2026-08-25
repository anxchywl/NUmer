import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _height = 48.0;
const _arrow = 24.0;

// the title of a tab that opens something, the arrow beside it says so
class TitleButton extends StatelessWidget {
  const TitleButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isOpen = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onTap;
  final bool isOpen;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return NumerPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _height),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AnimatedRotation(
                turns: isOpen ? 0.5 : 0,
                duration: NumerMotion.of(context, NumerMotion.slow),
                curve: NumerMotion.enter,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: _arrow,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
