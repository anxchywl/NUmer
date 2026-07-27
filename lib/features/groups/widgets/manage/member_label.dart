import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

class MemberLabel extends StatelessWidget {
  const MemberLabel(this.text, {super.key, this.isYou = false});

  final String text;
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(
        horizontal: NumerSpace.md,
        vertical: NumerSpace.xs,
      ),
      decoration: BoxDecoration(
        color: isYou ? scheme.secondaryContainer : null,
        border: isYou ? null : Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(NumerRadius.sm),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          text,
          style: context.text.labelStrong.copyWith(
            color: isYou ? scheme.onSecondaryContainer : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
