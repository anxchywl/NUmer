import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _height = 44.0;

// one word of the pill that hangs on a held tile or row
class HoldMenuItem extends StatelessWidget {
  const HoldMenuItem({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.isCurrent,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  // null for an action, which is not chosen but done
  final bool? isCurrent;

  @override
  Widget build(BuildContext context) {
    final isOn = isCurrent ?? false;
    return NumerPressable(
      onTap: onTap,
      selected: isCurrent,
      child: Container(
        height: _height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
        decoration: BoxDecoration(
          color: isOn ? Theme.of(context).colorScheme.secondaryContainer : null,
          borderRadius: BorderRadius.circular(NumerRadius.full),
        ),
        child: Text(
          label,
          maxLines: 1,
          style:
              (isCurrent == false
                      ? context.text.label
                      : context.text.labelStrong)
                  .copyWith(color: color),
        ),
      ),
    );
  }
}

// parts what removes from the rest
class HoldMenuDivider extends StatelessWidget {
  const HoldMenuDivider({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 20,
    margin: const EdgeInsets.symmetric(horizontal: NumerSpace.xs),
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}
