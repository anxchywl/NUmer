import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// the one action of an empty tile
class FacePill extends StatelessWidget {
  const FacePill({
    super.key,
    required this.label,
    required this.onTap,
    this.hasPlus = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool hasPlus;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.itemStrong.copyWith(color: colors.onPrimary),
    );
    return NumerPressable(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: EdgeInsets.only(left: 20, right: hasPlus ? 7 : 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(NumerRadius.full),
        ),
        child: hasPlus ? _withPlus(colors, text) : text,
      ),
    );
  }

  Widget _withPlus(ColorScheme colors, Widget text) => Row(
    children: [
      Expanded(child: text),
      const SizedBox(width: NumerSpace.sm),
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.onPrimary.withValues(alpha: 0.18),
        ),
        child: Icon(Icons.add, size: 20, color: colors.onPrimary),
      ),
    ],
  );
}
