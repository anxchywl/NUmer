import 'dart:math';
import 'dart:ui';

import '../../grid/home_widget.dart';

const double _gap = 8;
const double _tallest = 96;
const double _edgeBelow = 14;
const _rows = 3;

// where one card lies: the first on top, the ones below loose under it
class MarketSlot {
  const MarketSlot({
    required this.rect,
    this.degrees = 0,
    this.isShown = true,
    this.isOpen = true,
    this.depth = 0,
  });

  final Rect rect;
  final double degrees;
  final bool isShown;

  // shows its words and answers to a finger
  final bool isOpen;
  final int depth;
}

int marketCardsShown(HomeWidgetSize size) =>
    size == HomeWidgetSize.large ? _rows + 1 : 3;

MarketSlot marketSlot(
  HomeWidgetSize size, {
  required Size area,
  required int rank,
  required int count,
  required String id,
}) => size == HomeWidgetSize.large
    ? _inColumn(area, rank, count, id)
    : _inPile(size, area, rank, count, id);

MarketSlot _inPile(
  HomeWidgetSize size,
  Size area,
  int rank,
  int count,
  String id,
) {
  final isSmall = size == HomeWidgetSize.small;
  final edges = (count - 1).clamp(0, 2);
  final below = (isSmall ? const [0, 11, 14] : const [0, 14, 16])[edges];
  final rect = Offset.zero & Size(area.width, area.height - below);
  if (rank == 0) return MarketSlot(rect: rect);
  final depth = min(rank, 2);
  return MarketSlot(
    rect: rect.shift(_looseBy(id, depth == 1 ? 4 : 7)),
    degrees: _tilt(id, isSmall ? 5 : 3),
    isShown: rank <= 2,
    isOpen: false,
    depth: depth,
  );
}

MarketSlot _inColumn(Size area, int rank, int count, String id) {
  final rows = count.clamp(1, _rows);
  final below = count > _rows ? _edgeBelow : 0;
  final free = area.height - _gap * (rows - 1) - below;
  final height = min(_tallest, free / rows);
  final used = height * rows + _gap * (rows - 1) + below;
  final top = (area.height - used) / 2;
  final row = min(rank, _rows - 1);
  final rect = Rect.fromLTWH(
    0,
    top + row * (height + _gap),
    area.width,
    height,
  );
  if (rank < _rows) return MarketSlot(rect: rect);
  return MarketSlot(
    rect: rect.shift(_looseBy(id, 5)),
    degrees: _tilt(id, 3),
    isShown: rank == _rows,
    isOpen: false,
    depth: 1,
  );
}

Offset _looseBy(String id, double down) =>
    Offset((_chance(id, 'dx') * 2 - 1) * 4, down + _chance(id, 'dy') * 2 - 1);

double _tilt(String id, double most) =>
    (_chance(id, 'side') < 0.5 ? -1 : 1) *
    (1.5 + _chance(id, 'tilt') * (most - 1.5));

// from 0 to 1, always the same for a card so it never moves by itself
double _chance(String id, String salt) {
  var hash = 0x811c9dc5;
  for (final unit in '$id:$salt'.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  hash ^= hash >> 15;
  return (hash & 0xffff) / 0xffff;
}
