import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../grid/home_grid_controller.dart';
import '../home_anchors.dart';

const _target = 48.0;
const _circle = 32.0;

// the avatar, or plus and done while home is edited
class HomeHeaderActions extends StatelessWidget {
  const HomeHeaderActions({
    super.key,
    required this.controller,
    required this.anchors,
    required this.onAdd,
  });

  final HomeGridController controller;
  final HomeAnchors anchors;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final isEditing = controller.isEditing;
      return Stack(
        alignment: Alignment.centerRight,
        children: [
          _layer(!isEditing, const ShellAvatarButton()),
          _layer(isEditing, _editing(context)),
        ],
      );
    },
  );

  Widget _layer(bool isShown, Widget child) => IgnorePointer(
    ignoring: !isShown,
    child: ExcludeSemantics(
      excluding: !isShown,
      child: ExcludeFocus(
        excluding: !isShown,
        child: AnimatedOpacity(
          opacity: isShown ? 1 : 0,
          duration: NumerMotion.fast,
          curve: Curves.easeOut,
          child: child,
        ),
      ),
    ),
  );

  Widget _editing(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: l10n.homeAddWidget,
          excludeFromSemantics: true,
          child: NumerPressable(
            onTap: onAdd,
            semanticLabel: l10n.homeAddWidget,
            child: SizedBox.square(
              dimension: _target,
              child: Center(
                child: Container(
                  key: anchors.plus,
                  width: _circle,
                  height: _circle,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add,
                    size: 20,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ),
        NumerPressable(
          onTap: controller.leaveEdit,
          child: Container(
            height: _target,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
            child: Text(
              l10n.done,
              style: context.text.itemStrong.copyWith(color: scheme.primary),
            ),
          ),
        ),
      ],
    );
  }
}
