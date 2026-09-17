import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/hold_menu_item.dart';

const _line = 44.0;
const _gap = NumerSpace.xs;
const _from = 0.8;

typedef MemberAction = ({String label, bool isRemoval, VoidCallback run});

// a member somebody may change, a tap or a hold opens the actions under the role
class MemberMenu extends StatefulWidget {
  const MemberMenu({
    super.key,
    required this.name,
    required this.actions,
    required this.builder,
  });

  final String name;

  // empty while there is nothing to do about this member
  final List<MemberAction> actions;
  final Widget Function(BuildContext context, bool isOpen) builder;

  @override
  State<MemberMenu> createState() => _MemberMenuState();
}

class _MemberMenuState extends State<MemberMenu> {
  bool _isOpen = false;

  Future<void> _open() async {
    final box = context.findRenderObject()! as RenderBox;
    final navigator = Navigator.of(context);
    final origin = box.localToGlobal(
      Offset.zero,
      ancestor: navigator.context.findRenderObject(),
    );
    final route = _MenuRoute(
      row: origin & box.size,
      label: widget.name,
      actions: widget.actions,
      dismissLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      duration: NumerMotion.of(context, NumerMotion.base),
    );
    setState(() => _isOpen = true);
    final chosen = await navigator.push(route);
    if (!mounted) return;
    setState(() => _isOpen = false);
    chosen?.run();
  }

  @override
  Widget build(BuildContext context) {
    final row = widget.builder(context, _isOpen);
    if (widget.actions.isEmpty) return row;
    return GestureDetector(
      excludeFromSemantics: true,
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _open();
      },
      child: NumerPressable(
        style: NumerPressStyle.tile,
        onTap: _open,
        child: row,
      ),
    );
  }
}

class _MenuRoute extends PopupRoute<MemberAction> {
  _MenuRoute({
    required this.row,
    required this.label,
    required this.actions,
    required this.dismissLabel,
    required this.duration,
  });

  final Rect row;
  final String label;
  final List<MemberAction> actions;
  final String dismissLabel;
  final Duration duration;

  double get _height => _line * actions.length + 2 * NumerSpace.xs;

  // the page stays as it is behind so small a menu
  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => dismissLabel;

  @override
  Duration get transitionDuration => duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> _,
  ) {
    final shown = CurvedAnimation(
      parent: animation,
      curve: NumerMotion.enter,
      reverseCurve: NumerMotion.exit,
    );
    final screen = MediaQuery.sizeOf(context);
    final bottom = screen.height - MediaQuery.paddingOf(context).bottom;
    final isBelow = row.bottom + _gap + _height <= bottom;
    return Stack(
      children: [
        Positioned(
          left: row.left,
          top: isBelow ? row.bottom + _gap : max(0, row.top - _gap - _height),
          width: row.width,
          height: _height,
          child: Align(
            alignment: Alignment.centerRight,
            child: FadeTransition(
              opacity: shown,
              child: ScaleTransition(
                scale: shown.drive(Tween(begin: _from, end: 1)),
                alignment: isBelow ? Alignment.topRight : Alignment.bottomRight,
                child: _menu(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _menu(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: label,
      child: Container(
        height: _height,
        padding: const EdgeInsets.all(NumerSpace.xs),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(NumerRadius.tile),
          boxShadow: NumerShadow.lift(scheme.shadow, 0.8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final action in actions) _item(context, action)],
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, MemberAction action) {
    final scheme = Theme.of(context).colorScheme;
    return HoldMenuItem(
      label: action.label,
      color: action.isRemoval ? scheme.error : scheme.onSurface,
      onTap: () => Navigator.of(context).pop(action),
    );
  }
}
