import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'home_grid_packing.dart';
import 'home_widget.dart';

// closer than this two slots count as the same place
const _samePlace = 0.5;

// where a held tile would land: the order whose slot is nearest to its centre
List<int> nearestHomeOrder(
  List<HomePlacement> tiles,
  int heldId,
  double centerX,
  double centerY,
) {
  final centre = Offset(centerX, centerY);
  final now = packHomeGrid(tiles).rects;
  final held = tiles.firstWhere((tile) => tile.id == heldId);
  final rest = [
    for (final tile in tiles)
      if (tile.id != heldId) tile,
  ];
  final landings = [
    for (var at = 0; at <= rest.length; at++)
      _Landing([...rest.take(at), held, ...rest.skip(at)], heldId, centre, now),
  ];
  final nearest = landings.map((each) => each.distance).reduce(min);
  // a wide tile starts a row, so several orders can put it in the same place
  final best = landings
      .where((each) => each.distance < nearest + _samePlace)
      .reduce((a, b) => b.isBetterThan(a) ? b : a);
  return best.order;
}

class _Landing {
  _Landing(
    List<HomePlacement> tiles,
    int heldId,
    Offset centre,
    Map<int, Rect> now,
  ) : order = [for (final tile in tiles) tile.id] {
    final packed = packHomeGrid(tiles);
    distance = (packed.rects[heldId]!.center - centre).distance;
    height = packed.height;
    isCurrent = listEquals(order, now.keys.toList());
    displaced = order
        .where((id) => id != heldId && packed.rects[id] != now[id])
        .length;
  }

  final List<int> order;
  late final double distance;
  late final double height;
  late final bool isCurrent;
  late final int displaced;

  // the order that is there already, then the one without holes, then the calmest
  bool isBetterThan(_Landing other) {
    if (isCurrent != other.isCurrent) return isCurrent;
    if (height != other.height) return height < other.height;
    return displaced < other.displaced;
  }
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
