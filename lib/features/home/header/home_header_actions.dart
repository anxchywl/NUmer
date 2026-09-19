import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../grid/home_grid_controller.dart';
import '../home_anchors.dart';
import '../tour/home_hop.dart';

const _target = 48.0;
const _circle = 32.0;

// the avatar, or plus and done while home is edited
class HomeHeaderActions extends StatelessWidget {
  const HomeHeaderActions({
    super.key,
    required this.controller,
    required this.anchors,
    required this.onAdd,
    required this.frame,
  });

  final HomeGridController controller;
  final HomeAnchors anchors;
  final VoidCallback onAdd;

  // the streak around the avatar
  final Widget Function(Widget avatar) frame;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final isEditing = controller.isEditing;
      return Stack(
        alignment: Alignment.centerRight,
        children: [
          _layer(!isEditing, ShellAvatarButton(frame: frame)),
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
        NumerIconAction(
          tooltip: l10n.homeAddWidget,
          onPressed: onAdd,
          icon: _plus(scheme),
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

  Widget _plus(ColorScheme scheme) => HomeHop(
    isOn: controller.guide?.plusHops ?? false,
    child: Container(
      key: anchors.plus,
      width: _circle,
      height: _circle,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.add, size: 20, color: scheme.onPrimaryContainer),
    ),
  );
}
