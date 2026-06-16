import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/grid/home_grid_packing.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';

List<HomePlacement> _tiles(List<HomeWidgetSize> sizes) => [
  for (final (i, size) in sizes.indexed)
    HomePlacement(id: i, kind: HomeWidgetKind.today, size: size),
];

void main() {
  const s = HomeWidgetSize.small;
  const m = HomeWidgetSize.medium;
  const l = HomeWidgetSize.large;

  test('an empty grid has no height', () {
    expect(packHomeGrid(const []).height, 0);
  });

  test('the default layout fills three rows', () {
    final grid = packHomeGrid(_tiles([s, s, m, m]));
    expect(grid.rects[1], const Rect.fromLTWH(184, 0, 170, 170));
    expect(grid.rects[2], const Rect.fromLTWH(0, 184, 354, 170));
    expect(grid.height, 538);
  });

  test('a wide tile after one small leaves the hole and starts a row', () {
    final grid = packHomeGrid(_tiles([s, m, s]));
    expect(grid.rects[1]!.top, 184);
    expect(grid.rects[2]!.topLeft, const Offset(0, 368));
    expect(grid.height, 538);
  });

  test('a large tile takes two rows', () {
    final grid = packHomeGrid(_tiles([l, s]));
    expect(grid.rects[0]!.size, const Size(354, 354));
    expect(grid.rects[1]!.top, 368);
  });
}
