import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../home_widget_labels.dart';
import 'home_grid_controller.dart';
import 'home_widget.dart';

const homeMenuHeight = 52.0;
const _itemHeight = 44.0;
const _minWidth = 306.0;
const _gap = 14.0;
const _edgeGap = 12.0;

// top of the menu in screen units from the grid's origin, and whether it hangs below the tile
(double, bool) homeMenuTop({
  required Rect tile,
  required double gridTop,
  required double topEdge,
  required double bottomEdge,
}) {
  final below = bottomEdge - _edgeGap - (gridTop + tile.bottom + _gap);
  if (homeMenuHeight <= below) return (tile.bottom + _gap, true);
  final above = gridTop + tile.top - _gap - topEdge;
  if (homeMenuHeight <= above) {
    return (tile.top - _gap - homeMenuHeight, false);
  }
  // a tall tile leaves no room outside, so the menu sits on its lower edge
  final visibleBottom = (gridTop + tile.bottom).clamp(topEdge, bottomEdge);
  return (visibleBottom - gridTop - homeMenuHeight - NumerSpace.lg, false);
}

class HomeTileMenu extends StatelessWidget {
  const HomeTileMenu({
    super.key,
    required this.controller,
    required this.tile,
    required this.maxWidth,
    required this.alignment,
    required this.onRemove,
  });

  final HomeGridController controller;
  final HomePlacement tile;
  final double maxWidth;

  // the corner it grows out of
  final Alignment alignment;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): controller.closeMenu,
      },
      child: FocusScope(
        autofocus: true,
        child: AnimatedBuilder(
          animation: controller.menuShow,
          builder: (context, child) {
            final shown = controller.menuShow.value;
            return IgnorePointer(
              ignoring: !controller.isMenuOpen,
              child: FadeTransition(
                opacity: AlwaysStoppedAnimation(shown.clamp(0.0, 1.0)),
                child: Transform.scale(
                  scale: controller.reduced ? 1 : 0.85 + 0.15 * shown,
                  alignment: alignment,
                  child: child,
                ),
              ),
            );
          },
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: homeWidgetName(l10n, tile.kind),
            onDismiss: controller.closeMenu,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(NumerRadius.full),
                boxShadow: NumerShadow.lift(scheme.shadow, 0.8),
              ),
              child: _items(context, l10n),
            ),
          ),
        ),
      ),
    );
  }

  Widget _items(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: _minWidth),
          child: Padding(
            padding: const EdgeInsets.all(NumerSpace.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final size in HomeWidgetSize.values)
                  _size(context, homeSizeName(l10n, size), size),
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: NumerSpace.xs),
                  color: scheme.outlineVariant,
                ),
                _MenuItem(
                  label: l10n.homeWidgetRemove,
                  color: scheme.error,
                  onTap: () => onRemove(tile.id),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _size(BuildContext context, String label, HomeWidgetSize size) {
    final scheme = Theme.of(context).colorScheme;
    final isCurrent = size == tile.size;
    return _MenuItem(
      label: label,
      isCurrent: isCurrent,
      color: isCurrent ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
      onTap: () =>
          isCurrent ? controller.closeMenu() : controller.resize(tile.id, size),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.label,
    required this.color,
    required this.onTap,
    this.isCurrent,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool? isCurrent;

  @override
  Widget build(BuildContext context) {
    final isOn = isCurrent ?? false;
    return NumerPressable(
      onTap: onTap,
      selected: isCurrent,
      child: Container(
        height: _itemHeight,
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
