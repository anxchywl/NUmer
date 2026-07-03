import 'dart:ui';

import 'home_widget.dart';

// the sizes the tiles are drawn at, a wider or narrower screen scales them
abstract final class HomeGrid {
  static const double cell = 170;
  static const double gap = 14;
  static const double side = 18;
  static const double pitch = cell + gap;
  static const double width = cell * 2 + gap;
}

class PackedGrid {
  const PackedGrid(this.rects, this.height);

  final Map<int, Rect> rects;
  final double height;
}

Size homeTileSize(HomeWidgetSize size) => Size(
  size.columns * HomeGrid.pitch - HomeGrid.gap,
  size.rows * HomeGrid.pitch - HomeGrid.gap,
);

// tiles keep their order: a small one takes the next cell, a wider one starts a row
PackedGrid packHomeGrid(List<HomePlacement> order) {
  final rects = <int, Rect>{};
  var row = 0;
  var halfRow = false;
  for (final tile in order) {
    final isSmall = tile.size == HomeWidgetSize.small;
    if (!isSmall && halfRow) {
      row += 1;
      halfRow = false;
    }
    final column = halfRow ? 1 : 0;
    rects[tile.id] =
        Offset(column * HomeGrid.pitch, row * HomeGrid.pitch) &
        homeTileSize(tile.size);
    if (isSmall && !halfRow) {
      halfRow = true;
      continue;
    }
    halfRow = false;
    row += tile.size.rows;
  }
  final rows = row + (halfRow ? 1 : 0);
  return PackedGrid(
    rects,
    rows == 0 ? 0 : rows * HomeGrid.pitch - HomeGrid.gap,
  );
}
