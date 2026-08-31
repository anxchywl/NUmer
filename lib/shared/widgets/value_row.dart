import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'rolling_text.dart';

// the value is in the accent, it is what a tap changes
class ValueRow extends StatelessWidget {
  const ValueRow({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
    this.isMissing = false,
    this.isLoading = false,
  });

  final String title;
  final String value;

  // null for a value that only tells
  final VoidCallback? onTap;

  // what it belongs to cannot be saved like this
  final bool isMissing;

  // a spinner stands where the value was
  final bool isLoading;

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
    if (!isLoading) return RollingText(value, style: style);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: DefaultTextStyle(
        style: style,
        child: NumerButtonChild(
          label: value,
          loading: true,
          loadingHint: AppLocalizations.of(context)!.loadingHint,
        ),
      ),
    );
  }
}
