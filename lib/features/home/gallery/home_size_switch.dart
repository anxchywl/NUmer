import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../grid/home_widget.dart';
import '../home_widget_labels.dart';

const _segment = 92.0;
const _height = 44.0;

// its thumb follows the swipe between the pages
class HomeSizeSwitch extends StatelessWidget {
  const HomeSizeSwitch({
    super.key,
    required this.size,
    required this.pages,
    required this.page,
    required this.onSelect,
  });

  final HomeWidgetSize size;
  final Listenable pages;
  final double Function() page;
  final ValueChanged<HomeWidgetSize> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(NumerRadius.full);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(NumerSpace.xs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: radius,
      ),
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: pages,
            builder: (context, child) => Transform.translate(
              offset: Offset(page() * _segment, 0),
              child: child,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isDark ? scheme.outlineVariant : scheme.surface,
                borderRadius: radius,
              ),
              child: const SizedBox(width: _segment, height: _height),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in HomeWidgetSize.values)
                _option(context, option),
            ],
          ),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, HomeWidgetSize option) {
    final scheme = Theme.of(context).colorScheme;
    return NumerPressable(
      selected: option == size,
      onTap: () => onSelect(option),
      child: SizedBox(
        width: _segment,
        height: _height,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              homeSizeName(AppLocalizations.of(context)!, option),
              style: context.text.itemStrong.copyWith(
                color: option == size
                    ? scheme.onSurface
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
