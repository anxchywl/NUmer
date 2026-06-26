import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../grid/home_grid_packing.dart';
import '../grid/home_tile_surface.dart';
import '../grid/home_widget.dart';
import '../home_widget_labels.dart';
import 'home_gallery_wall.dart';
import 'home_size_switch.dart';

const _preview = 0.95;
const _maxTextScale = 1.5;

// one widget in its three sizes, a swipe or the switch goes between them
class HomeGallerySizes extends StatefulWidget {
  const HomeGallerySizes({
    super.key,
    required this.kind,
    required this.previewBuilder,
    required this.onAdd,
    required this.topInset,
  });

  final HomeWidgetKind kind;
  final HomeFaceBuilder previewBuilder;
  final void Function(HomeWidgetSize, Rect) onAdd;
  final double topInset;

  @override
  State<HomeGallerySizes> createState() => _HomeGallerySizesState();
}

class _HomeGallerySizesState extends State<HomeGallerySizes> {
  late final _pages = PageController(
    initialPage: homeWallSize(widget.kind).index,
  );
  late HomeWidgetSize _size = homeWallSize(widget.kind);
  final _boxes = [for (final _ in HomeWidgetSize.values) GlobalKey()];

  // its copy is on the way to home
  bool _isTaken = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(HomeWidgetSize size) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(size.index);
      return;
    }
    _pages.animateToPage(
      size.index,
      duration: NumerMotion.slow,
      curve: NumerMotion.enter,
    );
  }

  void _add() {
    final box = _boxes[_size.index].currentContext?.findRenderObject();
    if (box is! RenderBox || _isTaken) return;
    final corner = box.localToGlobal(Offset.zero);
    final end = box.localToGlobal(box.size.bottomRight(Offset.zero));
    setState(() => _isTaken = true);
    widget.onAdd(_size, Rect.fromPoints(corner, end));
  }

  double get _page => _pages.hasClients && _pages.position.hasContentDimensions
      ? _pages.page ?? _size.index.toDouble()
      : _size.index.toDouble();

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: _maxTextScale,
    child: Builder(builder: _body),
  );

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = context.text;
    return Padding(
      padding: EdgeInsets.only(
        top: widget.topInset,
        bottom: MediaQuery.paddingOf(context).bottom + NumerSpace.lg,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.xl),
            child: Column(
              children: [
                Text(
                  homeWidgetName(l10n, widget.kind),
                  textAlign: TextAlign.center,
                  style: text.pageTitle.copyWith(color: text.body.color),
                ),
                const SizedBox(height: NumerSpace.xs),
                Text(
                  homeWidgetDescription(l10n, widget.kind),
                  textAlign: TextAlign.center,
                  style: text.item.copyWith(color: text.meta.color),
                ),
              ],
            ),
          ),
          const SizedBox(height: NumerSpace.lg),
          Expanded(child: LayoutBuilder(builder: _stage)),
          const SizedBox(height: NumerSpace.lg),
          HomeSizeSwitch(
            size: _size,
            pages: _pages,
            page: () => _page,
            onSelect: _goTo,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              NumerSpace.lg,
              NumerSpace.lg,
              NumerSpace.lg,
              0,
            ),
            child: SizedBox(
              width: HomeGrid.width * HomeTileScale.of(context),
              child: FilledButton(
                onPressed: _add,
                child: Text(l10n.homeAddWidget),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stage(BuildContext context, BoxConstraints box) => PageView(
    controller: _pages,
    onPageChanged: (index) {
      HapticFeedback.selectionClick();
      setState(() => _size = HomeWidgetSize.values[index]);
    },
    children: [
      for (final size in HomeWidgetSize.values)
        HomeTileScale(
          scale: _scaleOf(context, size, box),
          child: _stagePage(size),
        ),
    ],
  );

  // only a size that does not fit a short screen is shown smaller
  double _scaleOf(
    BuildContext context,
    HomeWidgetSize size,
    BoxConstraints box,
  ) {
    final drawn = homeTileSize(size);
    return [
      HomeTileScale.of(context) * _preview,
      box.maxHeight / drawn.height,
      (box.maxWidth - NumerSpace.xl) / drawn.width,
    ].reduce(min);
  }

  Widget _stagePage(HomeWidgetSize size) {
    final l10n = AppLocalizations.of(context)!;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label:
          '${homeWidgetName(l10n, widget.kind)}, ${homeSizeName(l10n, size)}',
      image: true,
      excludeSemantics: true,
      child: Center(
        child: AnimatedBuilder(
          animation: _pages,
          builder: (context, child) {
            final near = (1 - (_page - size.index).abs()).clamp(0.0, 1.0);
            return FadeTransition(
              opacity: AlwaysStoppedAnimation(
                _isTaken && size == _size ? 0 : 0.4 + 0.6 * near,
              ),
              child: Transform.scale(
                scale: reduced ? 1 : 0.9 + 0.1 * near,
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: _boxes[size.index],
            child: HomeTileSurface(
              size: homeTileSize(size),
              child: RepaintBoundary(
                child: IgnorePointer(
                  child: HomeFaceBox(
                    size: size,
                    child: widget.previewBuilder(widget.kind, size),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
