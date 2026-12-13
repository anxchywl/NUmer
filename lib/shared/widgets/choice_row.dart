import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _rowHeight = 56.0;

// one of several answers, the chosen one is ticked
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.isChosen,
    required this.onTap,
  });

  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NumerPressable(
    selected: isChosen,
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _rowHeight),
      child: Row(
        spacing: NumerSpace.md,
        children: [
          Expanded(child: Text(label, style: context.text.itemStrong)),
          NumerSpringValue(
            value: isChosen ? 1 : 0,
            builder: (context, scale) => Transform.scale(
              scale: scale,
              child: Icon(
                Icons.check_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
