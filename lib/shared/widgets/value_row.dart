import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// the value is in the accent, it is what a tap changes
class ValueRow extends StatelessWidget {
  const ValueRow({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
    this.isMissing = false,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  // what it belongs to cannot be saved like this
  final bool isMissing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NumerPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(child: Text(title, style: context.text.item)),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: context.text.itemStrong.copyWith(
                  color: isMissing ? scheme.error : scheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
