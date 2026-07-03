import 'package:flutter/material.dart';

import 'grid/home_grid_controller.dart';

// empty space on home: a tap ends editing, a hold starts it
class HomeBackdrop extends StatelessWidget {
  const HomeBackdrop({
    super.key,
    required this.controller,
    required this.child,
  });

  final HomeGridController controller;
  final Widget child;

  void _onTap() =>
      controller.isMenuOpen ? controller.closeMenu() : controller.leaveEdit();

  void _onHold() {
    if (!controller.isMenuOpen) controller.enterEdit(haptic: true);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: _onTap,
    onLongPress: _onHold,
    child: child,
  );
}
