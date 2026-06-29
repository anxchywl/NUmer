import 'home_grid_packing.dart';
import 'home_widget.dart';

// where a held tile would land: the order whose slot is nearest to its centre
List<int> nearestHomeOrder(
  List<HomePlacement> tiles,
  int heldId,
  double centerX,
  double centerY,
) {
  final held = tiles.firstWhere((tile) => tile.id == heldId);
  final rest = [
    for (final tile in tiles)
      if (tile.id != heldId) tile,
  ];
  var best = tiles;
  double? bestDistance;
  for (var at = 0; at <= rest.length; at++) {
    final candidate = [...rest.take(at), held, ...rest.skip(at)];
    final slot = packHomeGrid(candidate).rects[heldId]!.center;
    final dx = slot.dx - centerX;
    final dy = slot.dy - centerY;
    final distance = dx * dx + dy * dy;
    if (bestDistance != null && distance >= bestDistance - 0.5) continue;
    bestDistance = distance;
    best = candidate;
  }
  return [for (final tile in best) tile.id];
}

// a small tile fills the first hole that moves nothing, anything else goes last
int freeHomeSlot(List<HomePlacement> tiles, HomeWidgetSize size) {
  if (size != HomeWidgetSize.small) return tiles.length;
  final before = packHomeGrid(tiles).rects;
  const added = HomePlacement(
    id: -1,
    kind: HomeWidgetKind.today,
    size: HomeWidgetSize.small,
  );
  for (var at = 0; at < tiles.length; at++) {
    final after = packHomeGrid([
      ...tiles.take(at),
      added,
      ...tiles.skip(at),
    ]).rects;
    if (tiles.every((tile) => after[tile.id] == before[tile.id])) return at;
  }
  return tiles.length;
}

// tiles that are stored but not shown keep their place in the full order
List<int> homeOrderWithHidden(List<HomePlacement> stored, List<int> shown) {
  final isShown = shown.toSet();
  final next = shown.iterator;
  return [
    for (final tile in stored)
      if (isShown.contains(tile.id)) (next..moveNext()).current else tile.id,
  ];
}
