import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'home_grid_packing.dart';
import 'home_widget.dart';

const _maxTextScale = 1.15;
const _crossFade = Duration(milliseconds: 280);

typedef HomeFaceBuilder = Widget Function(HomeWidgetKind, HomeWidgetSize);

// the fill and the rounded clip of a tile, its size may be mid animation
class HomeTileSurface extends StatelessWidget {
  const HomeTileSurface({
    super.key,
    required this.size,
    required this.child,
    this.lift = 0,
  });

  final Size size;
  final double lift;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scale = HomeTileScale.of(context);
    final radius = BorderRadius.circular(NumerRadius.tile * scale);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: lift > 0 ? NumerShadow.lift(scheme.shadow, lift) : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: scheme.surfaceContainerLow,
          child: SizedBox.fromSize(size: size * scale, child: child),
        ),
      ),
    );
  }
}

// how much larger than their drawing the tiles are on this screen
class HomeTileScale extends InheritedWidget {
  const HomeTileScale({super.key, required this.scale, required super.child});

  final double scale;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HomeTileScale>()?.scale ?? 1;

  @override
  bool updateShouldNotify(HomeTileScale old) => old.scale != scale;
}

// a face at its own size from the top left corner, whatever its box is doing
class HomeFaceBox extends StatelessWidget {
  const HomeFaceBox({super.key, required this.size, required this.child});

  final HomeWidgetSize size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final drawn = homeTileSize(size);
    final shown = drawn * HomeTileScale.of(context);
    return OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: shown.width,
      maxWidth: shown.width,
      minHeight: shown.height,
      maxHeight: shown.height,
      child: FittedBox(
        child: SizedBox.fromSize(
          size: drawn,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: _maxTextScale,
            child: child,
          ),
        ),
      ),
    );
  }
}

// keeps the face of the last size underneath while the new one appears
class HomeFaceSwitcher extends StatelessWidget {
  const HomeFaceSwitcher({
    super.key,
    required this.kind,
    required this.size,
    required this.builder,
  });

  final HomeWidgetKind kind;
  final HomeWidgetSize size;
  final HomeFaceBuilder builder;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: _crossFade,
    switchInCurve: const Interval(0.2, 1, curve: Curves.easeOut),
    switchOutCurve: const Interval(0.5, 1, curve: Curves.easeOut),
    layoutBuilder: (current, previous) =>
        Stack(fit: StackFit.expand, children: [...previous, ?current]),
    child: HomeFaceBox(
      key: ValueKey((kind, size)),
      size: size,
      child: builder(kind, size),
    ),
  );
}
