import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _rowHeight = 48.0;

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
    this.valueFlex = 2,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final int valueFlex;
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
                Expanded(
                  flex: valueFlex,
                  child: NumerRollingText(value, style: style),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
