import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import '../grid/home_grid_controller.dart';
import '../grid/home_grid_packing.dart';
import '../grid/home_widget.dart';
import 'home_tour.dart';

const _rowsLit = 2;

// what a step lights, from the most telling choice to the smallest, null when it is gone
({List<Rect> targets, double? radius})? homeTourTargets(
  HomeTour tour,
  double tileScale,
) {
  final anchors = tour.anchors;
  final grid = anchors.controller;
  final radius = NumerRadius.tile * tileScale;
  switch (tour.step) {
    case HomeTourStep.streak:
      return _single(anchors.streakRect);
    case HomeTourStep.add:
      return _single(anchors.plusRect);
    case HomeTourStep.move when !tour.isMoving:
      final tile = grid.slotOnScreen(tour.tileId ?? -1);
      return tile == null ? null : (targets: [tile], radius: radius);
    case HomeTourStep.move:
      final rows = _rows(grid, holding: tour.tileId);
      return rows.isEmpty ? null : (targets: rows, radius: radius);
    case HomeTourStep.widgets:
      final rows = _rows(grid);
      if (rows.isEmpty) return null;
      final first = grid.slotOnScreen(grid.tiles.first.id);
      return (targets: [...rows, ?first], radius: radius);
  }
}

({List<Rect> targets, double? radius})? _single(Rect? rect) =>
    rect == null ? null : (targets: [rect], radius: null);

// two rows of widgets, then one, always with the tile the user moves in them
List<Rect> _rows(HomeGridController grid, {int? holding}) => [
  for (var rows = _rowsLit; rows > 0; rows--) ?_lit(grid, rows, holding),
];

Rect? _lit(HomeGridController grid, int rows, int? holding) {
  final ids = {
    for (final HomePlacement(:id) in grid.tiles)
      if ((grid.slotOf(id)?.top ?? double.infinity) <
          rows * HomeGrid.pitch - HomeGrid.gap)
        id,
  };
  if (holding != null && (ids.length < 2 || !ids.contains(holding))) {
    // the smallest choice still has to say where the tile can go
    if (rows < _rowsLit) return null;
    ids.add(holding);
  }
  return ids
      .map(grid.slotOnScreen)
      .nonNulls
      .fold<Rect?>(null, (all, slot) => all?.expandToInclude(slot) ?? slot);
}
