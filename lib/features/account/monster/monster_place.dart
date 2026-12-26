import 'dart:math' as math;

import 'data/monster_signs.dart';
import 'monster_arms.dart';
import 'monster_clock.dart';
import 'monster_frame.dart';
import 'monster_hand.dart';
import 'monster_markup.dart';
import 'monster_night.dart';
import 'monster_shower.dart';

// where some of them ended up, the others are just there
enum MonsterPlace {
  none,
  police,
  rain,
  papers,
  confetti,
  snow,
  shower,
  night,
  desk,
}

const wallColour = '#C9CFD6';
const _wallInk = 'rgba(31,27,43,.32)';
const _paper = '#F6F1E4';
const _confetti = [
  ...['#F2545B', '#EDB83A', '#5FC24F', '#5B8DEF', '#FF9FC2', whiteColour],
];

// how much of the height is left for the figure
double roomOf(MonsterPlace place) => switch (place) {
  MonsterPlace.rain => 137,
  MonsterPlace.shower => 149,
  _ => 178,
};

typedef MonsterSurroundings = ({String back, String front});

MonsterSurroundings drawSurroundings(MonsterFrame frame) =>
    switch (frame.traits.place) {
      MonsterPlace.none => (back: '', front: ''),
      MonsterPlace.police => (back: _heights, front: _flash(frame)),
      MonsterPlace.rain => (
        back: _rain(const [80, 98, 116]),
        front: _rain(const [69, 137]) + outlined(_cloud),
      ),
      MonsterPlace.papers => (back: _papers, front: ''),
      MonsterPlace.snow => (
        back:
            _flakes(const [30, 74, 116, 164], 3.6) +
            _flakes(const [48, 174], 4.4),
        front: '',
      ),
      MonsterPlace.night => (back: nightBack, front: ''),
      MonsterPlace.desk => (back: '', front: ''),
      MonsterPlace.shower => (back: showerBack, front: showerFront),
      MonsterPlace.confetti => (
        back: _pieces(const [26, 62, 124, 168]),
        front: _pieces(const [40, 150]),
      ),
    };

// half of the round picture at this distance from its middle
double _reach(num distance) => math.sqrt(97 * 97 - distance * distance);

final _heights = [
  for (final (i, height) in [190, 170, 150].indexed)
    () {
      final y = 24 + i * 48, half = _reach(y - 100);
      return line(
            'M${r1(100 - half)} ${n(y)}H${r1(100 + half)}',
            _wallInk,
            2.4,
          ) +
          (i > 0
              ? words('$height', 100 - half + 17, y - 4, 10, _wallInk) +
                    words('$height', 100 + half - 17, y - 4, 10, _wallInk)
              : '');
    }(),
].join();

// two photos in a row, then a long wait
String _flash(MonsterFrame frame) => !frame.isLive
    ? ''
    : '<g opacity="0">${frame.clock.values('opacity', const [
            ...[0, .6, .605, .64, .66, .665, .72, 1],
          ], const ['0', '0', '.95', '0', '0', '.95', '0', '0'])}'
          '${dot(100, 100, 99, whiteColour)}</g>';

MonsterFront drawPlacard(MonsterFrame frame, MonsterArms arms) {
  final seed = frame.traits.seed;
  final (first, second) = monsterCharges[seed ~/ 5 % monsterCharges.length];
  final reach = mirrored(
    (side) => arms.limb(
      side,
      '${arms.curve(side, const [(18, 16), (18, 34)])} ${100 + side * 49} 177',
    ),
  );
  final hands = mirrored(
    (side) => place(100 + side * 48, 172, sideHand, side: side),
  );
  final board =
      pill(52, 147, 96, 45, '#2F2B3D', 4) +
      pill(55, 150, 90, 39, '#3B3650', 2.5);
  final text =
      words(first, 100, 161, 15, _paper, room: 56) +
      words(second, 100, 177, 15, _paper, room: 56);
  return (body: '$reach${outlined(board)}$text$hands', act: null);
}

// all of it inside the round picture, with air over the tallest head
final _cloud = place(
  100,
  26,
  dot(-18, 4, 13, '#7C8499') +
      dot(16, 5, 12, '#7C8499') +
      dot(-3, -4, 17, '#8F97AB') +
      pill(-30, 3, 58, 15, '#8F97AB', 7.5),
  scale: 1.02,
);

String _rain(List<int> places) => [
  for (final (i, x) in places.indexed)
    '<g>${loop('translate', '$x 40;${x - 10} ${r1(96 + _reach(x - 105))}', .9, (i * .27 + x * .02) % .8)}'
        '${line('M0 0l-1.6 12', '#6FB0EA', 4)}</g>',
].join();

String _flakes(List<int> places, num size) => [
  for (final (i, x) in places.indexed)
    _falling(i, x, 6 + i % 3 * .8, dot(0, 0, size, whiteColour)),
].join();

String _falling(int i, num x, num seconds, String body, {double margin = 6}) {
  final half = _reach(x - 100) - margin;
  final phase = round1(i * 7 % 11 * seconds / 11);
  final sway = i.isEven ? 7 : -7;
  return '<g>${loop('translate', '$x ${r1(100 - half)};${x + sway} 100;'
          '$x ${r1(100 + half)}', seconds, phase)}'
      '<g>${loop('rotate', i.isEven ? '0;180;360' : '360;170;0', seconds * .8, phase)}'
      '$body</g></g>';
}

String _pieces(List<int> places) => [
  for (final (i, x) in places.indexed)
    _falling(
      i + x,
      x,
      3.4 + (i + x) % 4 * .5,
      (i + x) % 3 == 0
          ? dot(0, 0, 3.6, _confetti[(i + x) % _confetti.length])
          : pill(-3, -5.5, 6, 11, _confetti[(i + x) % _confetti.length], 1),
    ),
].join();

final _papers = [
  for (final (i, (x, mark)) in [
    (32, 'F'),
    (82, '?'),
    (150, 'C'),
    (168, 'F'),
  ].indexed)
    _falling(
      i,
      x,
      5.5 + i % 3 * .7,
      outlined(pill(-10, -13, 20, 26, _paper, 1.5)) +
          words(mark, 0, 0, 15, '#D23B3B', room: 14) +
          line('M-5 9H5', '#B9B4A6', 1.6),
      margin: 23,
    ),
].join();
