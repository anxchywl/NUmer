import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';

import '../home_widget_labels.dart';
import '../tour/home_hop.dart';
import 'home_grid_controller.dart';
import 'home_tile_badge.dart';
import 'home_tile_gesture.dart';
import 'home_tile_motion.dart';
import 'home_tile_surface.dart';
import 'home_widget.dart';

// room around a tile so its badge can be touched outside the corner
const homeTileMargin = 8.0;
const _pressed = 0.97;

class HomeTile extends StatefulWidget {
  const HomeTile({
    super.key,
    required this.controller,
    required this.tile,
    required this.motion,
    required this.faceBuilder,
    required this.onRemove,
    this.isLeaving = false,
  });

  final HomeGridController controller;
  final HomePlacement tile;
  final HomeTileMotion motion;
  final HomeFaceBuilder faceBuilder;
  final ValueChanged<int> onRemove;
  final bool isLeaving;

  @override
  State<HomeTile> createState() => _HomeTileState();
}

class _HomeTileState extends State<HomeTile> {
  final _focus = FocusNode();
  late Widget _face;
  bool _isFocused = false;

  HomeGridController get _grid => widget.controller;
  int get _id => widget.tile.id;

  @override
  void initState() {
    super.initState();
    _face = _buildFace();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(HomeTile old) {
    super.didUpdateWidget(old);
    // the same instance keeps the face from rebuilding with the grid
    if (old.tile != widget.tile || old.faceBuilder != widget.faceBuilder) {
      _face = _buildFace();
    }
  }

  Widget _buildFace() => HomeFaceSwitcher(
    kind: widget.tile.kind,
    size: widget.tile.size,
    builder: widget.faceBuilder,
  );

  // its own menu is open and the tile stands above the dimmed page
  bool get _hasMenu => _grid.isMenuOpen && _grid.menuId == _id;

  bool get _hops {
    final guide = _grid.guide;
    return guide != null && guide.hops && guide.tileId == _id;
  }

  void _onPressing(bool down) {
    if (_grid.reduced) return;
    widget.motion.scaleTo(
      down ? _pressed : 1,
      down ? NumerSpring.press : NumerSpring.release,
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final isMenuKey =
        key == LogicalKeyboardKey.contextMenu ||
        (key == LogicalKeyboardKey.f10 &&
            HardwareKeyboard.instance.isShiftPressed);
    if (isMenuKey) {
      _grid.openMenu(_id);
      return KeyEventResult.handled;
    }
    if (!_grid.isEditing) return KeyEventResult.ignored;
    final by = switch (key) {
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowRight => 1,
      _ => 0,
    };
    if (by != 0) {
      _grid.moveBy(_id, by);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      _grid.openMenu(_id);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final motion = widget.motion;
    return AnimatedBuilder(
      animation: Listenable.merge([motion.placement, _grid.jiggle]),
      builder: (context, child) => Transform(
        transform: _transform(HomeTileScale.of(context)),
        child: child,
      ),
      child: _Fade(
        opacity: motion.opacity,
        child: IgnorePointer(
          ignoring: widget.isLeaving,
          child: ExcludeSemantics(
            excluding: widget.isLeaving,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(homeTileMargin),
                  child: EntranceReveal.tile(
                    order: _grid.tiles.indexOf(widget.tile),
                    outlineRadius: NumerRadius.tile * HomeTileScale.of(context),
                    child: _semantics(
                      context,
                      HomeHop(isOn: _hops, child: _gestures(_surface(context))),
                    ),
                  ),
                ),
                IgnorePointer(
                  ignoring: _grid.guide != null,
                  child: HomeTileBadge(
                    isShown:
                        _grid.isEditing &&
                        _grid.heldId != _id &&
                        !widget.isLeaving,
                    onTap: () => widget.onRemove(_id),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Matrix4 _transform(double unit) {
    final motion = widget.motion;
    final jiggle = _grid.jiggle;
    final sways = _grid.heldId == _id ? 0.0 : jiggle.amount;
    final rect = motion.rect;
    final middle = rect.size.center(Offset.zero) * unit;
    final bob = motion.sway.bobAt(jiggle.seconds) * sways;
    final toCentre = middle + const Offset(homeTileMargin, homeTileMargin);
    return Matrix4.identity()
      ..translateByDouble(
        rect.left * unit + middle.dx,
        rect.top * unit + middle.dy + bob,
        0,
        1,
      )
      ..rotateZ(motion.sway.angleAt(jiggle.seconds) * sways)
      ..scaleByDouble(motion.scale.value, motion.scale.value, 1, 1)
      ..translateByDouble(-toCentre.dx, -toCentre.dy, 0, 1);
  }

  void _pickUp(PointerDownEvent down) {
    if (_grid.guide?.tileId != _id) return;
    _grid.drag.carry(_id, down, widget.motion.rect.topLeft);
  }

  Widget _gestures(Widget child) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {
      HomeTileRecognizer:
          GestureRecognizerFactoryWithHandlers<HomeTileRecognizer>(
            () => HomeTileRecognizer(debugOwner: this),
            (recognizer) => recognizer
              ..isEditing = _grid.isEditing
              ..onPressing = _onPressing
              ..onGrab = ((down) {
                if (_grid.guide != null) return _pickUp(down);
                _grid.drag.press(_id, down, opensMenu: true);
              })
              ..onHold = ((down) {
                if (_grid.guide != null) return _pickUp(down);
                _grid.openMenu(_id, haptic: true);
                _grid.drag.press(_id, down, opensMenu: false);
              }),
          ),
    },
    child: child,
  );

  Widget _surface(BuildContext context) {
    final motion = widget.motion;
    final scheme = Theme.of(context).colorScheme;
    final outline = _isFocused
        ? BorderSide(color: scheme.primary, width: 2)
        : _grid.reduced && _grid.isEditing
        ? BorderSide(color: scheme.outline)
        : BorderSide.none;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          side: outline,
          borderRadius: BorderRadius.circular(
            NumerRadius.tile * HomeTileScale.of(context),
          ),
        ),
      ),
      child: AnimatedBuilder(
        animation: motion.shape,
        builder: (context, child) => HomeTileSurface(
          size: Size(motion.width.value, motion.height.value),
          lift: motion.lift.value,
          child: child!,
        ),
        // a moving tile is a moving layer, its face is painted once
        child: RepaintBoundary(
          child: AbsorbPointer(
            absorbing: _grid.isEditing || _hasMenu || _grid.guide != null,
            child: ExcludeSemantics(
              excluding: _grid.isEditing || _hasMenu,
              child: ExcludeFocus(excluding: _grid.isEditing, child: _face),
            ),
          ),
        ),
      ),
    );
  }

  Widget _semantics(BuildContext context, Widget child) {
    final l10n = AppLocalizations.of(context)!;
    final tile = widget.tile;
    final name = homeWidgetName(l10n, tile.kind);
    final at = _grid.tiles.indexOf(tile) + 1;
    return Semantics(
      container: true,
      label: _grid.isEditing
          ? '${l10n.homeWidgetPosition(name, at, _grid.tiles.length)}, '
                '${homeSizeName(l10n, tile.size)}'
          : name,
      onLongPressHint: l10n.homeWidgetOptions,
      onLongPress: () => _grid.openMenu(_id),
      onTap: _hasMenu
          ? _grid.closeMenu
          : _grid.isEditing
          ? () => _grid.openMenu(_id)
          : null,
      customSemanticsActions: {
        if (_grid.canMove(_id, -1))
          CustomSemanticsAction(label: l10n.homeMoveEarlier): () =>
              _grid.moveBy(_id, -1),
        if (_grid.canMove(_id, 1))
          CustomSemanticsAction(label: l10n.homeMoveLater): () =>
              _grid.moveBy(_id, 1),
        for (final size in HomeWidgetSize.values)
          if (size != tile.size)
            CustomSemanticsAction(label: homeSizeName(l10n, size)): () =>
                _grid.resize(_id, size),
        CustomSemanticsAction(label: l10n.homeWidgetRemove): () =>
            widget.onRemove(_id),
      },
      child: Focus(
        focusNode: _focus,
        canRequestFocus: _grid.isEditing && !widget.isLeaving,
        onKeyEvent: _onKey,
        onFocusChange: (_) => _updateFocus(),
        child: child,
      ),
    );
  }

  void _updateFocus() {
    final shows =
        _focus.hasPrimaryFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (shows != _isFocused) setState(() => _isFocused = shows);
  }
}

class _Fade extends AnimatedWidget {
  const _Fade({required Animation<double> opacity, required this.child})
    : super(listenable: opacity);

  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: AlwaysStoppedAnimation(
      (listenable as Animation<double>).value.clamp(0.0, 1.0),
    ),
    child: child,
  );
}
