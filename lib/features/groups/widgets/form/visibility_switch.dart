import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../../models/group.dart';
import 'visibility_cards.dart';

const _height = 44.0;
const _target = 48.0;
const _lockedFill = 0.5;

// the outlined two part pill of the settings, null onSelect locks it
class VisibilitySwitch extends StatelessWidget {
  const VisibilitySwitch({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final GroupVisibility selected;
  final ValueChanged<GroupVisibility>? onSelect;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.outlineVariant;
    return SizedBox(
      height: _target,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: _height,
            clipBehavior: Clip.antiAlias,
            foregroundDecoration: BoxDecoration(
              border: Border.all(color: line),
              borderRadius: BorderRadius.circular(NumerRadius.full),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(NumerRadius.full),
            ),
            child: Row(
              children: [
                for (final visibility in GroupVisibility.values) ...[
                  if (visibility.index > 0)
                    VerticalDivider(width: 1, thickness: 1, color: line),
                  Expanded(child: _fill(context, visibility)),
                ],
              ],
            ),
          ),
          Row(
            children: [
              for (final visibility in GroupVisibility.values)
                Expanded(child: _label(context, visibility)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fill(BuildContext context, GroupVisibility visibility) {
    final fill = Theme.of(context).colorScheme.secondaryContainer;
    final alpha = visibility != selected
        ? 0.0
        : onSelect == null
        ? _lockedFill
        : 1.0;
    return AnimatedContainer(
      duration: NumerMotion.of(context, NumerMotion.base),
      color: fill.withValues(alpha: alpha),
      child: const SizedBox.expand(),
    );
  }

  Widget _label(BuildContext context, GroupVisibility visibility) {
    final scheme = Theme.of(context).colorScheme;
    final onSelect = this.onSelect;
    final (label, icon) = visibilityLook(
      AppLocalizations.of(context)!,
      visibility,
    );
    final isChosen = visibility == selected;
    return NumerPressable(
      selected: isChosen,
      onTap: onSelect == null ? null : () => onSelect(visibility),
      child: Container(
        height: _target,
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: NumerSpace.sm,
            children: [
              Icon(
                icon,
                size: 18,
                color: isChosen ? scheme.primary : scheme.onSurfaceVariant,
              ),
              Text(
                label,
                style: context.text.item.copyWith(
                  fontWeight: isChosen ? FontWeight.w700 : FontWeight.w500,
                  color: isChosen && onSelect != null
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
