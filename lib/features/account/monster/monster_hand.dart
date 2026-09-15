import 'data/monster_kind.dart';
import 'monster_markup.dart';

const _size = 20;
const _thumb = 8.5;
const _edge = 2.1;

// a soft round hand from the tips of its fingers to the wrist
String _mitt(num tips, num wrist, [num y = 1]) =>
    _shape(tips, wrist, y) + _knuckles(tips, y);

String _shape(num tips, num wrist, num y) {
  final d =
      'M${r1(tips + _size / 2)} ${r1(y)}L${r1(wrist - _size / 2)} ${r1(y)}';
  return line(d, inkColour, _size + _edge * 2) + line(d, '{0}', _size);
}

// two short lines are enough to read as fingers
String _knuckles(num tips, num y) => [
  for (final dy in [-3.4, 3.4])
    line(
      'M${r1(tips + .5)} ${r1(y + dy)}L${r1(tips + 6)} ${r1(y + dy)}',
      inkColour,
      2,
    ),
].join();

// in front of the thing, or under one that lies on it
String drawGrip(MonsterItem item) => switch (item.grip) {
  MonsterGrip.cup => _mitt(-item.half * 1.1, 13),
  MonsterGrip.fist => _mitt(-item.half - 7, item.half + 9),
  MonsterGrip.palm => _shape(-item.half * .5 - 10, 19, 10),
};

// one hand at the side of a thing two hands hold
final sideHand = _mitt(-13, 10);

// the arm that waves draws the outline round both
final openPalm = [
  line('M-1 -14V0', '{0}', _size),
  line('M-6 0L-16 -7', '{0}', _thumb),
  for (final x in [-4.2, 2.2]) line('M$x -23.5V-18', inkColour, 2),
].join();
