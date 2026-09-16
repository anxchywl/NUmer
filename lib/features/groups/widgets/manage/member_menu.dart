import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/hold_menu_item.dart';

const _height = 52.0;
const _line = 44.0;

// more words do not fit in one line of the pill
const _inOneLine = 2;
const _gap = 14.0;
const _lift = 0.02;
const _dim = 0.2;

// around the row, which has no background of its own on the page
const _halo = NumerSpace.md;

typedef MemberAction = ({String label, bool isRemoval, VoidCallback run});

// a member somebody may change, a tap or a hold lifts the row over its actions
class MemberMenu extends StatefulWidget {
  const MemberMenu({
    super.key,
    required this.name,
    required this.actions,
    required this.child,
  });

  final String name;

  // empty while there is nothing to do about this member
  final List<MemberAction> actions;
  final Widget child;

  @override
  State<MemberMenu> createState() => _MemberMenuState();
}

class _MemberMenuState extends State<MemberMenu> {
  final _row = GlobalKey();

  Future<void> _open() async {
    final boundary =
        _row.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final navigator = Navigator.of(context);
    final picture = boundary.toImageSync(
      pixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
    final origin = boundary.localToGlobal(
      Offset.zero,
      ancestor: navigator.context.findRenderObject(),
    );
    final route = _MenuRoute(
      row: origin & boundary.size,
      picture: picture,
      label: widget.name,
      actions: widget.actions,
      scrim: Theme.of(context).colorScheme.scrim,
      dismissLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      duration: NumerMotion.of(context, NumerMotion.slow),
    );
    final chosen = await navigator.push(route);
    if (mounted) chosen?.run();
  }

  @override
  Widget build(BuildContext context) {
    final row = RepaintBoundary(key: _row, child: widget.child);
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
    required this.picture,
    required this.label,
    required this.actions,
    required this.scrim,
    required this.dismissLabel,
    required this.duration,
  });

  final Rect row;
  final ui.Image picture;
  final String label;
  final List<MemberAction> actions;
  final Color scrim;
  final String dismissLabel;
  final Duration duration;

  bool get _isColumn => actions.length > _inOneLine;

  double get _pillHeight =>
      _isColumn ? _height + _line * (actions.length - 1) : _height;

  @override
  Color? get barrierColor => scrim.withValues(alpha: _dim);

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => dismissLabel;

  @override
  Duration get transitionDuration => duration;

  @override
  void dispose() {
    picture.dispose();
    super.dispose();
  }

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
    final lifted = row.inflate(_halo);
    final isBelow = lifted.bottom + _gap + _pillHeight <= bottom;
    return Stack(
      children: [
        Positioned.fromRect(
          rect: lifted,
          child: IgnorePointer(child: _copy(context, shown)),
        ),
        Positioned(
          left: row.left,
          top: isBelow
              ? lifted.bottom + _gap
              : max(0, lifted.top - _gap - _pillHeight),
          width: row.width,
          height: _pillHeight,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FadeTransition(
              opacity: shown,
              child: ScaleTransition(
                scale: shown.drive(Tween(begin: 0.85, end: 1)),
                alignment: isBelow ? Alignment.topLeft : Alignment.bottomLeft,
                child: _pill(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _copy(BuildContext context, Animation<double> shown) {
    final scheme = Theme.of(context).colorScheme;
    return FadeTransition(
      opacity: shown,
      child: ScaleTransition(
        scale: shown.drive(Tween(begin: 1, end: 1 + _lift)),
        child: Container(
          padding: const EdgeInsets.all(_halo),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(NumerRadius.tile),
            boxShadow: NumerShadow.lift(scheme.shadow, 1),
          ),
          child: RawImage(image: picture, fit: BoxFit.fill),
        ),
      ),
    );
  }

  Widget _pill(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: label,
      child: Container(
        height: _pillHeight,
        padding: const EdgeInsets.all(NumerSpace.xs),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(
            _isColumn ? NumerRadius.tile : NumerRadius.full,
          ),
          boxShadow: NumerShadow.lift(scheme.shadow, 0.8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _isColumn
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final action in actions) _item(context, action),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, action) in actions.indexed) ...[
                      if (index > 0) const HoldMenuDivider(),
                      _item(context, action),
                    ],
                  ],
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
