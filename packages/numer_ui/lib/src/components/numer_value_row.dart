import 'package:flutter/material.dart';

import '../tokens/numer_space.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'numer_button_child.dart';
import 'numer_pressable.dart';
import 'numer_rolling_text.dart';

// the value is in the accent, it is what a tap changes
class NumerValueRow extends StatelessWidget {
  const NumerValueRow({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
    this.isMissing = false,
    this.isLoading = false,
    this.loadingHint = '',
  });

  final String title;
  final String value;

  // null for a value that only tells
  final VoidCallback? onTap;

  // what it belongs to cannot be saved like this
  final bool isMissing;

  // a spinner stands where the value was
  final bool isLoading;
  final String loadingHint;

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
            Expanded(child: _value(context, scheme)),
          ],
        ),
      ),
    );
  }

  Widget _value(BuildContext context, ColorScheme scheme) {
    final style = context.text.itemStrong.copyWith(
      color: isMissing
          ? scheme.error
          : onTap == null && !isLoading
          ? scheme.onSurfaceVariant
          : scheme.primary,
    );
    if (!isLoading) return NumerRollingText(value, style: style);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: DefaultTextStyle(
        style: style,
        child: NumerButtonChild(
          label: value,
          loading: true,
          loadingHint: loadingHint,
        ),
      ),
    );
  }
}
