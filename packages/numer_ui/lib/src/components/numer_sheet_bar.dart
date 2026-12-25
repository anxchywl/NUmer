import 'package:flutter/material.dart';

import '../tokens/numer_motion.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'numer_button_child.dart';
import 'numer_icon_action.dart';

const _target = 48.0;
const _iconSize = 28.0;
const _disabledAlpha = 0.38;

// the top of one step in a sheet, a centred title between its actions
class NumerSheetBar extends StatelessWidget {
  const NumerSheetBar({
    super.key,
    required this.title,
    this.onBack,
    this.hasBack = true,
    this.leading,
    this.actions = const [],
  });

  final String title;

  // null while there is no way back, for example during a save
  final VoidCallback? onBack;

  // false on the first step of a sheet
  final bool hasBack;

  // stands where the way back would, on a first step
  final NumerSheetBarAction? leading;
  final List<NumerSheetBarAction> actions;

  @override
  Widget build(BuildContext context) {
    final sides = actions.length > 1 ? actions.length : 1;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _target),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: _target * sides),
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.text.figureSmall,
              ),
            ),
          ),
          if (hasBack || leading != null)
            PositionedDirectional(
              start: -(_target - _iconSize) / 2,
              child: hasBack
                  ? NumerSheetBarAction(
                      icon: Icons.arrow_back_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: onBack,
                    )
                  : leading!,
            ),
          PositionedDirectional(
            end: -(_target - _iconSize) / 2,
            child: Row(mainAxisSize: MainAxisSize.min, children: actions),
          ),
        ],
      ),
    );
  }
}

class NumerSheetBarAction extends StatelessWidget {
  const NumerSheetBarAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isDestructive = false,
    this.isLoading = false,
    this.loadingHint = '',
    this.isShown = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isDestructive;
  final bool isLoading;
  final String loadingHint;

  // away it keeps its room, so it fades in where it stands
  final bool isShown;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = isDestructive ? colors.error : colors.primary;
    if (isLoading) {
      return SizedBox.square(
        dimension: _target,
        child: Center(
          child: NumerButtonChild(
            label: '',
            loading: true,
            loadingHint: '$tooltip, $loadingHint',
          ),
        ),
      );
    }
    return AnimatedOpacity(
      duration: NumerMotion.of(context, NumerMotion.slow),
      curve: NumerMotion.enter,
      opacity: isShown ? 1 : 0,
      child: IgnorePointer(
        ignoring: !isShown,
        child: ExcludeFocus(
          excluding: !isShown,
          child: ExcludeSemantics(
            excluding: !isShown,
            child: NumerIconAction(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(
                icon,
                size: _iconSize,
                color: onPressed == null
                    ? color.withValues(alpha: _disabledAlpha)
                    : color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
