import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// one way to track a habit, said with an example
class HabitTypeRow extends StatelessWidget {
  const HabitTypeRow({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = isSelected ? scheme.onSecondaryContainer : scheme.onSurface;
    final soft = isSelected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    return NumerPressable(
      selected: isSelected,
      onTap: onTap,
      child: AnimatedContainer(
        duration: NumerMotion.of(context, NumerMotion.base),
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(
          horizontal: NumerSpace.lg,
          vertical: NumerSpace.md,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.secondaryContainer
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(NumerRadius.lg),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: soft),
            const SizedBox(width: NumerSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.text.itemStrong.copyWith(color: ink),
                  ),
                  Text(hint, style: context.text.label.copyWith(color: soft)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
