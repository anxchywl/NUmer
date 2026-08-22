import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _height = 48.0;
const _line = 2.0;
const _lineGap = 2.0;

// the title of a tab that opens something, the line under it says so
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
          // the line hangs below, so the name stands where a plain title does
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              Positioned(
                left: 0,
                right: 0,
                bottom: -_lineGap - _line,
                child: AnimatedContainer(
                  duration: NumerMotion.of(context, NumerMotion.base),
                  height: _line,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isOpen ? 1 : 0.38),
                    borderRadius: BorderRadius.circular(NumerRadius.full),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
