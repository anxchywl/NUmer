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
              child: sized,
            ),
    );
  }
}

// reacts to a press and does nothing else, so readers and the keyboard skip it
class HomeFaceBounce extends StatelessWidget {
  const HomeFaceBounce({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: NumerPressable(onTap: () {}, child: child),
    ),
  );
}
