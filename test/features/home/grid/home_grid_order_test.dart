import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/grid/home_grid_order.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';

HomePlacement _tile(int id, HomeWidgetSize size) =>
    HomePlacement(id: id, kind: HomeWidgetKind.today, size: size);

const _small = HomeWidgetSize.small;
const _medium = HomeWidgetSize.medium;

void main() {
  final tiles = [_tile(1, _small), _tile(2, _small), _tile(3, _medium)];

  test('a held tile goes to the slot nearest to its centre', () {
    expect(nearestHomeOrder(tiles, 1, 85, 85), [1, 2, 3]);
    expect(nearestHomeOrder(tiles, 1, 269, 85), [2, 1, 3]);
    expect(nearestHomeOrder(tiles, 3, 177, 60), [3, 1, 2]);
  });

  test('a small tile fills a hole, others go last', () {
    final withHole = [_tile(1, _small), _tile(2, _medium), _tile(3, _medium)];

    expect(freeHomeSlot(withHole, _small), 1);
    expect(freeHomeSlot(withHole, _medium), 3);
    expect(freeHomeSlot(tiles, _small), 3);
    expect(freeHomeSlot(const [], _small), 0);
  });

  test('a tile that is not shown keeps its place', () {
    final stored = [for (var id = 1; id <= 4; id++) _tile(id, _small)];

    expect(homeOrderWithHidden(stored, [4, 1, 3]), [4, 2, 1, 3]);
  });
}
