import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../grid/home_grid_controller.dart';
import '../grid/home_grid_packing.dart';
import '../grid/home_tile_surface.dart';
import '../grid/home_widget.dart';

// a copy of a new tile above the add sheet, until the real one takes over on the grid
class HomeFloater {
  HomeFloater(this._controller);

  final HomeGridController _controller;
  final _entries = <OverlayEntry>{};

  // flies from the sheet to the slot it was given
  void fly(OverlayState overlay, HomePlacement tile, Rect from, Widget face) {
    // the tour adds one without a sound, which its zone carries
    final land = Zone.current.bindCallback(() => _controller.land(tile.id));
    _insert(
      overlay,
      (done) => _FlyingTile(
        controller: _controller,
        tile: tile,
        from: from,
        face: face,
        onLand: land,
        onDone: done,
      ),
    );
  }

  // stays under the finger while the sheet leaves
  void carry(
    OverlayState overlay,
    HomePlacement tile,
    Animation<double> sheet,
    Widget face,
  ) => _insert(
    overlay,
    (done) => _CarriedTile(
      controller: _controller,
      tile: tile,
      sheet: sheet,
      face: face,
      onDone: done,
    ),
  );

  void _insert(OverlayState overlay, Widget Function(VoidCallback) build) {
    late final OverlayEntry entry;
    void done() {
      if (!_entries.remove(entry)) return;
      entry.remove();
      entry.dispose();
    }

    entry = OverlayEntry(
      builder: (_) =>
          IgnorePointer(child: ExcludeSemantics(child: build(done))),
    );
    _entries.add(entry);
    overlay.insert(entry);
  }

  void dispose() {
    for (final entry in _entries) {
      entry.remove();
      entry.dispose();
    }
    _entries.clear();
  }
}

class _FlyingTile extends StatefulWidget {
  const _FlyingTile({
    required this.controller,
    required this.tile,
    required this.from,
    required this.face,
    required this.onLand,
    required this.onDone,
  });

  final HomeGridController controller;
  final HomePlacement tile;
  final Rect from;
  final Widget face;
  final VoidCallback onLand;
  final VoidCallback onDone;

  @override
  State<_FlyingTile> createState() => _FlyingTileState();
}

class _FlyingTileState extends State<_FlyingTile>
    with TickerProviderStateMixin {
  late final _path = AnimationController.unbounded(vsync: this, value: 0);
  late final _fade = AnimationController(
    vsync: this,
    duration: NumerMotion.base,
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    _path.springTo(1, NumerSpring.settle).then((_) {
      if (!mounted) return;
      widget.onLand();
      _fade.reverse().then((_) => widget.onDone());
    });
  }

  @override
  void dispose() {
    _path.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Copy(
    controller: widget.controller,
    size: widget.tile.size,
    animation: _path,
    fade: _fade,
    face: widget.face,
    lift: () => 1 - _path.value,
    rect: () {
      final to = widget.controller.slotOnScreen(widget.tile.id);
      return to == null ? widget.from : Rect.lerp(widget.from, to, _path.value);
    },
  );
}

class _CarriedTile extends StatefulWidget {
  const _CarriedTile({
    required this.controller,
    required this.tile,
    required this.sheet,
    required this.face,
    required this.onDone,
  });

  final HomeGridController controller;
  final HomePlacement tile;
  final Animation<double> sheet;
  final Widget face;
  final VoidCallback onDone;

  @override
  State<_CarriedTile> createState() => _CarriedTileState();
}

class _CarriedTileState extends State<_CarriedTile>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: NumerMotion.base,
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    // the tile can vanish while its copy still fades
    _motion;
    widget.sheet.addStatusListener(_onSheet);
    // without animations the sheet left before this was built
    if (widget.sheet.isDismissed) _onSheet(AnimationStatus.dismissed);
  }

  late final _motion = widget.controller.motionOf(widget.tile.id);

  void _onSheet(AnimationStatus status) {
    if (status != AnimationStatus.dismissed) return;
    widget.sheet.removeStatusListener(_onSheet);
    widget.controller.show(widget.tile.id);
    _fade.reverse().then((_) => widget.onDone());
  }

  @override
  void dispose() {
    widget.sheet.removeStatusListener(_onSheet);
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = _motion;
    return _Copy(
      controller: widget.controller,
      size: widget.tile.size,
      animation: motion.placement,
      fade: _fade,
      face: widget.face,
      lift: () => motion.lift.value,
      rect: () {
        final rect = widget.controller.screenRectOf(widget.tile.id);
        if (rect == null) return null;
        final grown = rect.size * motion.scale.value;
        return Rect.fromCenter(
          center: rect.center,
          width: grown.width,
          height: grown.height,
        );
      },
    );
  }
}

class _Copy extends StatelessWidget {
  const _Copy({
    required this.controller,
    required this.size,
    required this.animation,
    required this.fade,
    required this.face,
    required this.lift,
    required this.rect,
  });

  final HomeGridController controller;
  final HomeWidgetSize size;
  final Listenable animation;
  final Animation<double> fade;
  final Widget face;
  final double Function() lift;
  final Rect? Function() rect;

  @override
  Widget build(BuildContext context) {
    final unit = controller.viewport.scale;
    final drawn = homeTileSize(size);
    return FadeTransition(
      opacity: fade,
      child: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: Alignment.topLeft,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              animation,
              controller.viewport.scroll,
            ]),
            builder: (context, child) {
              final at = rect();
              if (at == null) return const SizedBox.shrink();
              final grown = at.width / (drawn.width * unit);
              return Transform(
                transform: Matrix4.identity()
                  ..translateByDouble(at.left, at.top, 0, 1)
                  ..scaleByDouble(grown, grown, 1, 1),
                child: HomeTileScale(
                  scale: unit,
                  child: HomeTileSurface(
                    size: drawn,
                    lift: lift(),
                    child: child!,
                  ),
                ),
              );
            },
            child: RepaintBoundary(
              child: HomeFaceBox(size: size, child: face),
            ),
          ),
        ),
      ),
    );
  }
}
