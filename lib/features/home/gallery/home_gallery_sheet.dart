import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../grid/home_grid_controller.dart';
import '../grid/home_tile_surface.dart';
import '../grid/home_widget.dart';
import 'home_floater.dart';
import 'home_gallery_sizes.dart';
import 'home_gallery_wall.dart';

const _maxHeight = 0.8;
const _maxWidth = 640.0;
const _bar = 64.0;
const _open = Duration(milliseconds: 400);
const _close = Duration(milliseconds: 250);

Future<void> showHomeGallery(
  BuildContext context, {
  required HomeGridController controller,
  required HomeFloater floater,
  required Set<HomeWidgetKind> hidden,
  required HomeFaceBuilder previewBuilder,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final reduced = MediaQuery.disableAnimationsOf(context);
  final slide = AnimationController(
    vsync: navigator,
    duration: reduced ? Duration.zero : _open,
    reverseDuration: reduced ? Duration.zero : _close,
  );
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    transitionAnimationController: slide,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * _maxHeight,
      maxWidth: _maxWidth,
    ),
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(NumerRadius.xl)),
    ),
    clipBehavior: Clip.antiAlias,
    // tiles are drawn on the page colour, as on home
    builder: (context) => Material(
      color: Theme.of(context).colorScheme.surface,
      child: HomeTileScale(
        scale: controller.viewport.scale,
        child: _GallerySheet(
          controller: controller,
          floater: floater,
          hidden: hidden,
          previewBuilder: previewBuilder,
          slide: slide,
        ),
      ),
    ),
  );
}

class _GallerySheet extends StatefulWidget {
  const _GallerySheet({
    required this.controller,
    required this.floater,
    required this.hidden,
    required this.previewBuilder,
    required this.slide,
  });

  final HomeGridController controller;
  final HomeFloater floater;
  final Set<HomeWidgetKind> hidden;
  final HomeFaceBuilder previewBuilder;

  // the sheet owns it, the route leaves a given controller to its giver
  final AnimationController slide;

  @override
  State<_GallerySheet> createState() => _GallerySheetState();
}

class _GallerySheetState extends State<_GallerySheet>
    with SingleTickerProviderStateMixin {
  late final _detail = AnimationController.unbounded(vsync: this, value: 0);
  HomeWidgetKind? _kind;
  bool _showsSizes = false;
  HomePlacement? _carried;
  ModalRoute<void>? _route;

  HomeGridController get _grid => widget.controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _grid.removeListener(_closeAfterCarry);
    _detail.dispose();
    final slide = widget.slide;
    // the barrier of the closing route still listens in this frame
    WidgetsBinding.instance.addPostFrameCallback((_) => slide.dispose());
    super.dispose();
  }

  void _showSizes(HomeWidgetKind? kind) {
    setState(() {
      _kind = kind ?? _kind;
      _showsSizes = kind != null;
    });
    _detail
        .springTo(
          kind == null ? 0 : 1,
          NumerSpring.sheet,
          velocity: _detail.velocity,
        )
        .whenCompleteOrCancel(() {
          if (mounted && !_showsSizes) setState(() => _kind = null);
        });
  }

  void _add(HomeWidgetSize size, Rect from) {
    final kind = _kind;
    if (kind == null || !_showsSizes || _carried != null) return;
    final reduced = _grid.reduced;
    final overlay = Overlay.of(context, rootOverlay: true);
    final tile = _carried = _grid.add(kind, size);
    if (!reduced) {
      widget.floater.fly(
        overlay,
        tile,
        from,
        widget.previewBuilder(kind, size),
      );
    }
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_grid.slotOf(tile.id) case final slot?) {
        _grid.viewport.reveal(slot, reduced: reduced);
      }
      if (reduced) _grid.land(tile.id, fade: true);
    });
  }

  void _carry(HomeWallItem item, PointerDownEvent down, Rect rect) {
    if (_carried != null || _showsSizes || _grid.drag.isActive) return;
    final (kind, size) = item;
    final tile = _grid.add(kind, size);
    setState(() => _carried = tile);
    widget.floater.carry(
      Overlay.of(context, rootOverlay: true),
      tile,
      widget.slide,
      widget.previewBuilder(kind, size),
    );
    _grid.drag.carry(tile.id, down, _grid.viewport.toGrid(rect.topLeft));
    // popping now would cancel the finger, so the route stays until it lets go
    widget.slide.reverse();
    _grid.addListener(_closeAfterCarry);
  }

  void _closeAfterCarry() {
    if (_grid.heldId == _carried?.id || !mounted) return;
    _grid.removeListener(_closeAfterCarry);
    final route = _route;
    // back or another account closed it already, which is what ended the carry
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_showsSizes,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _showSizes(null);
      },
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: l10n.homeAddWidget,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * _maxHeight,
          child: ClipRect(
            child: Stack(
              children: [
                _page(isSizes: false, child: _wall()),
                if (_kind case final kind?)
                  _page(isSizes: true, child: _sizes(kind)),
                _titleBar(l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _wall() => HomeGalleryWall(
    hidden: widget.hidden,
    onHome: {for (final tile in _grid.tiles) tile.kind},
    carried: _carried?.kind,
    previewBuilder: widget.previewBuilder,
    onOpen: _showSizes,
    onHold: _carry,
    topInset: _bar + NumerSpace.md,
  );

  Widget _sizes(HomeWidgetKind kind) => HomeGallerySizes(
    key: ValueKey(kind),
    kind: kind,
    previewBuilder: widget.previewBuilder,
    onAdd: _add,
    topInset: _bar + NumerSpace.sm,
  );

  Widget _page({required bool isSizes, required Widget child}) {
    final isShown = isSizes == _showsSizes;
    final color = Theme.of(context).colorScheme.surface;
    return Positioned.fill(
      key: ValueKey(isSizes),
      child: AnimatedBuilder(
        animation: _detail,
        builder: (context, child) {
          final t = _detail.value.clamp(0.0, 1.0);
          if (_grid.reduced) {
            return FadeTransition(
              opacity: AlwaysStoppedAnimation(isSizes ? t : 1 - t),
              child: child,
            );
          }
          return FractionalTranslation(
            translation: Offset(isSizes ? 1 - t : -0.3 * t, 0),
            child: child,
          );
        },
        child: IgnorePointer(
          ignoring: !isShown,
          child: ExcludeSemantics(
            excluding: !isShown,
            child: ExcludeFocus(
              excluding: !isShown,
              child: ColoredBox(color: color, child: child),
            ),
          ),
        ),
      ),
    );
  }

  Widget _titleBar(AppLocalizations l10n) {
    final labels = MaterialLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: _bar,
      child: ColoredBox(
        color: scheme.surface,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 36,
                height: 5,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(NumerRadius.full),
                ),
              ),
            ),
            _barItem(
              Alignment.center,
              isShown: !_showsSizes,
              child: Text(l10n.homeAddWidget, style: context.text.heading),
            ),
            _barItem(
              Alignment.centerLeft,
              isShown: _showsSizes,
              child: _RoundButton(
                icon: Icons.arrow_back_ios_new,
                label: labels.backButtonTooltip,
                onTap: () => _showSizes(null),
              ),
            ),
            _barItem(
              Alignment.centerRight,
              isShown: true,
              child: _RoundButton(
                icon: Icons.close,
                label: labels.closeButtonTooltip,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barItem(
    Alignment alignment, {
    required bool isShown,
    required Widget child,
  }) => Padding(
    padding: const EdgeInsets.only(
      top: NumerSpace.sm,
      left: NumerSpace.sm,
      right: NumerSpace.sm,
    ),
    child: Align(
      alignment: alignment,
      child: IgnorePointer(
        ignoring: !isShown,
        child: ExcludeSemantics(
          excluding: !isShown,
          child: AnimatedOpacity(
            opacity: isShown ? 1 : 0,
            duration: NumerMotion.base,
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NumerIconAction(
      tooltip: label,
      onPressed: onTap,
      icon: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: scheme.onSurfaceVariant),
      ),
    );
  }
}
