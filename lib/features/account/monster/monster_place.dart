import 'dart:math' as math;

import 'data/monster_signs.dart';
import 'monster_arms.dart';
import 'monster_clock.dart';
import 'monster_frame.dart';
import 'monster_hand.dart';
import 'monster_markup.dart';

// where some of them ended up, the others are just there
enum MonsterPlace { none, police, rain, papers, confetti, snow }

const wallColour = '#C9CFD6';
const _wallInk = 'rgba(31,27,43,.32)';
const _paper = '#F6F1E4';
const _confetti = [
  ...['#F2545B', '#EDB83A', '#5FC24F', '#5B8DEF', '#FF9FC2', whiteColour],
];

// how much of the height is left for the figure
double roomOf(MonsterPlace place) => place == MonsterPlace.rain ? 146 : 178;

typedef MonsterSurroundings = ({String back, String front});

MonsterSurroundings drawSurroundings(MonsterFrame frame) =>
    switch (frame.traits.place) {
      MonsterPlace.none => (back: '', front: ''),
      MonsterPlace.police => (back: _heights, front: _flash(frame)),
      MonsterPlace.rain => (
        back: _rain(const [38, 58, 78, 122, 142, 160]),
        front: _rain(const [48, 68, 132, 152]) + outlined(cloud(100, 26)),
      ),
      MonsterPlace.papers => (back: _papers, front: ''),
      MonsterPlace.snow => (
        back: _garland + _flakes(const [30, 58, 88, 116, 146, 172], 3.6),
        front: _flakes(const [44, 72, 130, 158], 4.4),
      ),
      MonsterPlace.confetti => (
        back: _pieces(const [22, 47, 70, 96, 124, 151, 176]),
        front: _pieces(const [34, 60, 141, 166]),
      ),
    };

// half of the round picture at this distance from its middle
double _reach(num distance) => math.sqrt(97 * 97 - distance * distance);

final _heights = [
  for (final (i, height) in [190, 180, 170, 160, 150, 140].indexed)
    () {
      final y = 24 + i * 24, half = _reach(y - 100);
      return line(
            'M${r1(100 - half)} ${n(y)}H${r1(100 + half)}',
            _wallInk,
            i.isEven ? 2.6 : 1.4,
          ) +
          (i.isEven && i > 0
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
    (side) => place(
      100 + side * 48,
      172,
      drawSideHand(frame.traits.gripOf(side)),
      side: side,
    ),
  );
  final board =
      pill(52, 147, 96, 45, '#2F2B3D', 4) +
      pill(55, 150, 90, 39, '#3B3650', 2.5);
  final number = '$seed'.padLeft(4, '0');
  final text =
      words('NU $number', 100, 154.5, 7, '#B9B4CC', room: 50) +
      words(first, 100, 166, 15, _paper, room: 56) +
      words(second, 100, 180, 15, _paper, room: 56);
  return (body: '$reach${outlined(board)}$text$hands', act: null);
}

String cloud(num x, num y) => place(
  x,
  y,
  dot(-18, 4, 13, '#7C8499') +
      dot(16, 5, 12, '#7C8499') +
      dot(-3, -4, 17, '#8F97AB') +
      pill(-30, 3, 58, 15, '#8F97AB', 7.5),
  scale: 1.7,
);

String _rain(List<int> places) => [
  for (final (i, x) in places.indexed)
    '<g>${loop('translate', '$x 46;${x - 10} ${r1(96 + _reach(x - 105))}', .9, (i * 5 + x) % 9 * .1)}'
        '${line('M0 0l-1.6 12', '#6FB0EA', 4)}</g>',
].join();

String _flakes(List<int> places, num size) => [
  for (final (i, x) in places.indexed)
    _falling(i, x, 6 + i % 3 * .8, dot(0, 0, size, whiteColour)),
].join();

final _garland =
    line('M22 44Q60 74 100 44 140 74 178 44', 'rgba(20,16,31,.5)', 2.4) +
    [
      for (final (i, (x, y)) in [
        (34, 53),
        (52, 59),
        (72, 58),
        (90, 50),
        (110, 50),
        (128, 58),
        (148, 59),
        (166, 53),
      ].indexed)
        '<circle cx="$x" cy="${y + 4}" r="5" '
            'fill="${_confetti[i % _confetti.length]}">'
            '<animate attributeName="opacity" values="1;.3;1" dur="1.8s" '
            'begin="-${n(round1(i * .4))}s" repeatCount="indefinite"/></circle>',
    ].join();

String _falling(int i, num x, num seconds, String body) {
  final half = _reach(x - 100) - 6;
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
    (24, 'F'),
    (50, 'D'),
    (82, '?'),
    (118, 'F'),
    (150, 'C'),
    (176, 'F'),
  ].indexed)
    _falling(
      i,
      x,
      5.5 + i % 3 * .7,
      outlined(pill(-10, -13, 20, 26, _paper, 1.5)) +
          words(mark, 0, 0, 15, '#D23B3B', room: 14) +
          line('M-5 9H5', '#B9B4A6', 1.6),
    ),
].join();
