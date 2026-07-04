import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../grid/home_grid_packing.dart';
import '../grid/home_widget.dart';

const homeFaceMaxTextScale = 1.15;

// the tile size, its text scale limit and the press of the whole tile
class HomeFaceFrame extends StatelessWidget {
  const HomeFaceFrame({
    super.key,
    required this.size,
    required this.child,
    this.onTap,
    this.semanticLabel,
  });

  final HomeWidgetSize size;
  final Widget child;

  // null draws a tile that does not react
  final VoidCallback? onTap;

  // hides the semantics of the child, so leave it out when the child has buttons
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final sized = SizedBox.fromSize(size: homeTileSize(size), child: child);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: homeFaceMaxTextScale,
      child: onTap == null
          ? Semantics(
              label: semanticLabel,
              excludeSemantics: semanticLabel != null,
              child: sized,
            )
          : NumerPressable(
              onTap: onTap,
              style: NumerPressStyle.tile,
              semanticLabel: semanticLabel,
              child: _TileTap(onTap: onTap, child: sized),
            ),
    );
  }
}

// a part of a tile that reacts on its own, readers and the keyboard use the tile
class HomeFaceBounce extends StatelessWidget {
  const HomeFaceBounce({super.key, required this.child, this.onTap});

  final Widget child;

  // opens what the tile opens when left out
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: NumerPressable(
        onTap: onTap ?? _TileTap.of(context) ?? () {},
        child: child,
      ),
    ),
  );
}

class _TileTap extends InheritedWidget {
  const _TileTap({required this.onTap, required super.child});

  final VoidCallback? onTap;

  static VoidCallback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TileTap>()?.onTap;

  @override
  bool updateShouldNotify(_TileTap old) => old.onTap != onTap;
}
