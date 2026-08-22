import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../home_dim.dart';
import '../home_widget_labels.dart';
import 'home_grid_controller.dart';
import 'home_grid_packing.dart';
import 'home_remove_question.dart';
import 'home_tile.dart';
import 'home_tile_menu.dart';
import 'home_tile_surface.dart';
import 'home_widget.dart';

// far enough to cover whatever follows the grid on the page
const _scrimReach = 4000.0;

class HomeGridView extends StatelessWidget {
  const HomeGridView({
    super.key,
    required this.controller,
    required this.faceBuilder,
    required this.sideInset,
  });

  final HomeGridController controller;
  final HomeFaceBuilder faceBuilder;

  // the grid takes the whole page width, so what leaves its columns still gets touches
  final double sideInset;

  Future<void> _remove(BuildContext context, int id) async {
    final tile = controller.tileOf(id);
    if (tile == null) return;
    controller.closeMenu();
    final name = homeWidgetName(AppLocalizations.of(context)!, tile.kind);
    if (await askToRemoveHomeWidget(context, name)) controller.remove(id);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final scale = controller.viewport.scale;
      return SizedBox(
        width: double.infinity,
        height: controller.height * scale + NumerSpace.sm,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: sideInset,
              top: NumerSpace.sm,
              child: SizedBox.shrink(key: controller.viewport.originKey),
            ),
            if (controller.tiles.isEmpty) const _NoWidgets(),
            for (final tile in controller.leaving)
              _tile(context, tile, isLeaving: true),
            for (final tile in controller.tiles)
              if (tile.id != controller.raisedId) _tile(context, tile),
            _scrim(),
            if (controller.tileOf(controller.raisedId ?? -1) case final tile?)
              _tile(context, tile),
            if (controller.tileOf(controller.menuId ?? -1) case final tile?)
              _menu(context, tile, scale),
          ],
        ),
      );
    },
  );

  Widget _tile(
    BuildContext context,
    HomePlacement tile, {
    bool isLeaving = false,
  }) => Positioned(
    key: ValueKey(tile.id),
    left: sideInset,
    top: NumerSpace.sm,
    child: HomeTile(
      controller: controller,
      tile: tile,
      motion: controller.motionOf(tile.id),
      faceBuilder: faceBuilder,
      isLeaving: isLeaving,
      onRemove: (id) => _remove(context, id),
    ),
  );

  Widget _scrim() => Positioned(
    key: const ValueKey('scrim'),
    left: 0,
    right: 0,
    top: 0,
    height: _scrimReach,
    child: HomeDim(controller: controller),
  );

  Widget _menu(BuildContext context, HomePlacement tile, double scale) {
    final rect = controller.motionOf(tile.id).target;
    final viewport = controller.viewport;
    final box = rect.topLeft * scale & rect.size * scale;
    final (top, isBelow) = homeMenuTop(
      tile: box,
      gridTop: viewport.origin?.dy ?? 0,
      topEdge: viewport.topEdge,
      bottomEdge: viewport.bottomEdge,
    );
    final isRight = tile.size == HomeWidgetSize.small && rect.left > 0;
    return Positioned(
      key: const ValueKey('menu'),
      left: isRight ? null : sideInset,
      right: isRight ? sideInset : null,
      top: NumerSpace.sm + top,
      height: homeMenuHeight,
      child: HomeTileMenu(
        controller: controller,
        tile: tile,
        maxWidth: HomeGrid.width * scale,
        alignment: Alignment(isRight ? 1 : -1, isBelow ? -1 : 1),
        onRemove: (id) => _remove(context, id),
      ),
    );
  }
}

class _NoWidgets extends StatelessWidget {
  const _NoWidgets();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(NumerSpace.xxl),
    child: Center(
      child: Text(
        AppLocalizations.of(context)!.homeNoWidgets,
        style: context.text.label,
      ),
    ),
  );
}
