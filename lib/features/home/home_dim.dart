import 'package:flutter/material.dart';

import 'grid/home_grid_controller.dart';

const _dim = 0.2;

// darkens the page around the tile whose menu is open, a touch closes the menu
class HomeDim extends StatelessWidget {
  const HomeDim({super.key, required this.controller});

  final HomeGridController controller;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.scrim;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => IgnorePointer(
        ignoring: !controller.isMenuOpen,
        child: BlockSemantics(blocking: controller.isMenuOpen, child: child),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: controller.closeMenu,
        child: AnimatedBuilder(
          animation: controller.menuShow,
          builder: (context, _) => ColoredBox(
            color: color.withValues(
              alpha: _dim * controller.menuShow.value.clamp(0.0, 1.0),
            ),
          ),
        ),
      ),
    );
  }
}
