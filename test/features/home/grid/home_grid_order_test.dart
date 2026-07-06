import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/grid/home_grid_order.dart';
import 'package:numer_app/features/home/grid/home_grid_packing.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';

HomePlacement _tile(int id, HomeWidgetSize size) =>
    HomePlacement(id: id, kind: HomeWidgetKind.today, size: size);

const _small = HomeWidgetSize.small;
const _medium = HomeWidgetSize.medium;

PackedGrid _pack(List<HomePlacement> tiles, List<int> order) => packHomeGrid([
  for (final id in order) tiles.firstWhere((tile) => tile.id == id),
]);

Iterable<List<int>> _orders(List<int> order, int held) sync* {
  final rest = [...order]..remove(held);
  for (var at = 0; at <= rest.length; at++) {
    yield [...rest.take(at), held, ...rest.skip(at)];
  }
}

void main() {
  final tiles = [_tile(1, _small), _tile(2, _small), _tile(3, _medium)];

  test('a held tile goes to the slot nearest to its centre', () {
    expect(nearestHomeOrder(tiles, 1, 85, 85), [1, 2, 3]);
    expect(nearestHomeOrder(tiles, 1, 269, 85), [2, 1, 3]);
    expect(nearestHomeOrder(tiles, 3, 177, 60), [3, 1, 2]);
  });

  group('on a home of two small and two medium tiles', () {
    final home = [
      _tile(1, _small),
      _tile(2, _small),
      _tile(3, _medium),
      _tile(4, _medium),
    ];
    final now = packHomeGrid(home).rects;

    test('a tile that is held but not moved keeps its place', () {
      for (final MapEntry(key: id, value: slot) in now.entries) {
        final order = nearestHomeOrder(
          home,
          id,
          slot.center.dx,
          slot.center.dy + 12,
        );
        expect(order, [1, 2, 3, 4], reason: 'tile $id');
      }
    });

    for (final (held, over, order) in [
      (1, 2, [2, 1, 3, 4]),
      (2, 1, [2, 1, 3, 4]),
      (3, 1, [3, 1, 2, 4]),
      (3, 2, [3, 1, 2, 4]),
      (3, 4, [1, 2, 4, 3]),
      (4, 1, [4, 1, 2, 3]),
      (4, 2, [4, 1, 2, 3]),
      (4, 3, [1, 2, 4, 3]),
    ]) {
      test('tile $held over tile $over gives $order', () {
        final at = now[over]!.center;
        expect(nearestHomeOrder(home, held, at.dx, at.dy), order);
      });
    }

    test('no tile over any row leaves a hole that can be avoided', () {
      for (final held in now.keys) {
        for (final at in now.values.map((slot) => slot.center)) {
          final chosen = nearestHomeOrder(home, held, at.dx, at.dy);
          final packed = _pack(home, chosen);
          for (final other in _orders(chosen, held)) {
            final rival = _pack(home, other);
            if (rival.rects[held] != packed.rects[held]) continue;
            if (listEquals(chosen, [1, 2, 3, 4])) continue;
            expect(
              packed.height,
              lessThanOrEqualTo(rival.height),
              reason: '$held at $at: $chosen, better $other',
            );
          }
        }
      }
    });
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
