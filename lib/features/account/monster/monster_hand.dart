import 'data/monster_kind.dart';
import 'monster_markup.dart';

// how many ways there are to hold any one thing
const gripWays = 5;

const _finger = 7;
const _edge = 2.1;

typedef _Bone = (num x, num y, num toX, num toY, num width);

// where a finger starts at the knuckles, and its tip
typedef _Finger = ({num rootY, num x, num y});

// one outline round all of it, so the fingers belong to a hand
String _hand(List<_Bone> bones) {
  String draw(String colour, num extra) => [
    for (final (x, y, toX, toY, width) in bones)
      line(
        'M${r1(x)} ${r1(y)}L${r1(toX)} ${r1(toY)}',
        colour,
        round1(width + extra),
      ),
  ].join();
  return draw(inkColour, _edge * 2) + draw('{0}', 0);
}

String _fingers(num knuckle, List<_Finger> fingers, {num palm = 15}) =>
    _hand([
      for (final (:rootY, :x, :y) in fingers) (x, y, knuckle, rootY, _finger),
      (knuckle + 1, -3, knuckle + 1, 5, palm),
    ]) +
    _gaps(knuckle, fingers);

// a line between neighbours, where they lie side by side
String _gaps(num knuckle, List<_Finger> fingers) => [
  for (var i = 1; i < fingers.length; i++)
    if (fingers[i].y - fingers[i - 1].y < 9)
      _gap(knuckle, fingers[i - 1], fingers[i]),
].join();

String _gap(num knuckle, _Finger upper, _Finger lower) {
  final x = upper.x > lower.x ? upper.x : lower.x;
  final y = (upper.y + lower.y) / 2, root = (upper.rootY + lower.rootY) / 2;
  final endX = x + (knuckle - x) * .7, endY = y + (root - y) * .7;
  return line(
    'M${r1(x - 1.5)} ${r1(y)}L${r1(endX)} ${r1(endY)}',
    inkColour,
    1.9,
  );
}

// the part behind the thing it holds
String drawGrip(MonsterItem item, int way) => switch (item.grip) {
  MonsterGrip.cup => _hand([(4, 1, 4, 3, 21)]),
  MonsterGrip.fist => _hand([(item.half, 1, item.half + 2, 2, 20)]),
  // the fingers lie under it, their tips show at the far edge
  MonsterGrip.palm => _hand([
    (8, 8, 10, 6, 20),
    for (final (i, y) in _under(way).indexed)
      (8, 5 + i * 3, -item.half - 4 + i * 3, y, _finger),
  ]),
};

List<num> _under(int way) => switch (way) {
  1 => const [-2, 6, 15],
  2 => const [],
  4 => const [-7, 3, 13],
  _ => const [-3, 3, 9],
};

// the part in front of it
String drawFist(MonsterItem item, int way) => switch (item.grip) {
  MonsterGrip.cup => _roundCup(item, way),
  MonsterGrip.fist => _roundHandle(item, way),
  MonsterGrip.palm => _overEdge(way),
};

List<_Finger> _closed(num tip) => [
  (rootY: -7, x: tip + 5, y: -9.3),
  (rootY: -2, x: tip + 3.5, y: -2.9),
  (rootY: 3.2, x: tip + 4.3, y: 3.5),
  (rootY: 8.3, x: tip + 6.7, y: 9.9),
];

String _roundHandle(MonsterItem item, int way) {
  final half = item.half, tip = -half - 2.5, knuckle = half + 1.5;
  final closed = _closed(tip);
  final over = _hand([(knuckle + 1, -6, -half * .35, -11.5, 7.6)]);
  final joint = dot(knuckle + 1, -3.5, 5.6, '{0}');
  return switch (way) {
    // the little finger sticks out
    1 =>
      _fingers(knuckle, [
            ...closed.take(3),
            (rootY: 7.5, x: tip - 6, y: 15.5),
          ]) +
          over +
          joint,
    // the first finger points past it
    2 =>
      _fingers(knuckle, closed.sublist(1)) +
          _hand([(knuckle, -5, -half - 6, -17.5, _finger)]) +
          joint,
    // two fingers hold it, the others are spread
    3 =>
      _fingers(knuckle, [
            (rootY: -1, x: tip - 6.5, y: 0),
            (rootY: 3.5, x: tip - 6, y: 9.5),
            (rootY: 7.5, x: tip - 1.5, y: 17.5),
          ]) +
          _hand([
            (knuckle, -5, half * .2, -13.5, _finger),
            (half * .2, -13.5, -half - 1, -8.5, _finger),
          ]) +
          joint,
    // thumb up
    4 =>
      _fingers(knuckle, closed) +
          _hand([(knuckle + 1.5, -5, knuckle + 3, -18.5, 7.8)]) +
          joint,
    _ => _fingers(knuckle, closed) + over + joint,
  };
}

String _roundCup(MonsterItem item, int way) {
  final tip = -item.half * 1.25;
  final closed = _closed(tip);
  return switch (way) {
    // the little finger sticks out
    1 => _fingers(4, [...closed.take(3), (rootY: 8.5, x: tip - 1, y: 17)]),
    // one finger is up, about to say something
    2 => _fingers(4, [(rootY: -6, x: tip + 7, y: -18.5), ...closed.skip(1)]),
    // spread wide
    3 => _fingers(4, [
      (rootY: -6, x: tip + 5, y: -14.5),
      (rootY: -2, x: tip + 1.5, y: -4.8),
      (rootY: 3.5, x: tip + 2, y: 5),
      (rootY: 8, x: tip + 6, y: 14.5),
    ]),
    // from below, the fingers go up
    4 => _fingers(4, [
      (rootY: -5, x: tip + 8, y: -16),
      (rootY: -1, x: tip + 4, y: -10.5),
      (rootY: 4, x: tip + 3, y: -4),
      (rootY: 8.5, x: tip + 4.5, y: 2.6),
    ]),
    _ => _fingers(4, closed),
  };
}

String _overEdge(int way) {
  const nail = 'M1.2 -7.6L3.4 -5.9';
  return switch (way) {
    // the fingers are in front, the thumb is behind
    2 => _fingers(11, const [
      (rootY: 0, x: -4, y: -8),
      (rootY: 3, x: -7, y: -1.2),
      (rootY: 7, x: -5, y: 5.6),
      (rootY: 10, x: 0, y: 12),
    ]),
    // the thumb lies flat along the edge
    3 => _hand([(12, 9, 11, 4, 11), (11, 4, -4, 1, 8)]),
    _ =>
      _hand([(12, 9, 11, 3, 11), (11, 3, 1, -6, 8)]) + line(nail, '{2}', 2.2),
  };
}

// one hand at the side of a thing two hands hold, its fingers point inwards
String drawSideHand(int way) {
  const closed = <_Finger>[
    (rootY: -6, x: -9.5, y: -9),
    (rootY: -1, x: -12, y: -2.6),
    (rootY: 4, x: -11, y: 3.8),
    (rootY: 9, x: -7.5, y: 10),
  ];
  return switch (way) {
    // one finger taps
    1 => _fingers(5, [(rootY: -6, x: -8, y: -16), ...closed.skip(1)], palm: 13),
    // spread wide
    2 => _fingers(5, const [
      (rootY: -5, x: -7, y: -15),
      (rootY: -1, x: -12, y: -5.4),
      (rootY: 4, x: -12, y: 4.2),
      (rootY: 8, x: -7, y: 13.5),
    ], palm: 13),
    // only the thumb is in front
    3 => _hand([(7, 3, 5, 2, 12), (5, 2, -7, -5, 8.2)]),
    // the little finger holds it from below
    4 => _fingers(5, [...closed.take(3), (rootY: 8, x: -5, y: 17)], palm: 13),
    _ => _fingers(5, closed, palm: 13),
  };
}

final openPalm = [
  for (final d in ['M-9 -8L-13 -19', 'M-1 -11L-1 -25', 'M7 -9L10 -21'])
    line(d, '{0}', 9),
  line('M-9 2L-19-5', '{0}', 8.5),
  dot(-1, -2, 12, '{0}'),
  line('M-7 1Q0-4 6 0', '{1}', 2.5),
].join();
