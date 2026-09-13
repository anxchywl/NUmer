import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/rolling_text.dart';

const _rowHeight = 52.0;

// rows that belong together
class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(NumerRadius.tile),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.value = '',
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final style = context.text.item.copyWith(color: muted);
    return NumerPressable(
      style: NumerPressStyle.tile,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _rowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
          child: Row(
            spacing: NumerSpace.md,
            children: [
              Icon(icon, color: muted),
              Expanded(flex: 3, child: Text(title, style: context.text.item)),
              if (value.isNotEmpty)
                Expanded(flex: 2, child: RollingText(value, style: style)),
            ],
          ),
        ),
      ),
    );
  }
}
