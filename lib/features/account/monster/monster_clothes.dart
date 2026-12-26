import 'dart:math' as math;

import 'data/monster_kind.dart';
import 'monster_frame.dart';
import 'monster_markup.dart';
import 'monster_place.dart';

const _prints = ['ok', 'C+', '404', 'meh', ':|', 'no.'];

const _gold = '#B98A1C';
const _tube = '#3B4356';

// cut from the body itself, so it always fits
String drawSuit(MonsterFrame frame) {
  if (!frame.isDressed) return '';
  final area = '${frame.neckline(10, 20)}L200 230H0z';
  final hem = frame.hasHood
      ? line('M74 196Q100 204 126 196', '{8}', 3)
      : line(frame.neckline(10, 20), '{8}', 6);
  return '${fill(area, '{8}')}<g transform="translate(-5 0)">'
      '<g clip-path="url(#b)">${fill(area, '{5}')}</g></g>'
      '${frame.hasHood ? '' : _print(frame)}$hem';
}

String _print(MonsterFrame frame) {
  final traits = frame.traits;
  // a thing in the hands is enough
  if (traits.legend != null || traits.held != null || traits.hasBook) return '';
  if (traits.seed % 3 != 0) {
    return line('M20 168Q100 184 180 168', '{6}', 9) +
        line('M20 178Q100 194 180 178', '{8}', 2.5);
  }
  final shade = const [0, 6, 7, 9].contains(traits.colour)
      ? inkColour
      : whiteColour;
  return words(_prints[traits.seed % _prints.length], 100, 178, 20, shade);
}

String drawMarks(MonsterFrame frame) {
  if (!frame.kind.hasMarks) return '';
  final outline = frame.outline;
  return switch (frame.traits.marks) {
    0 || 1 => egg(100, 184, outline.widthAt(175) * .66, 38, '{2}'),
    2 => [
      for (final (x, y, r) in [
        (-.82, 74, 5),
        (-.66, 63, 3.5),
        (.84, 78, 4.5),
        (.8, 150, 5),
        (-.8, 160, 6),
        (.55, 172, 4),
      ])
        dot(100 + x * outline.widthAt(y), y, r, '{1}'),
    ].join(),
    3 => [
      for (final y in [160, 176])
        line('M40 ${y}Q100 ${y + 14} 160 $y', '{1}', 7),
    ].join(),
    _ => '',
  };
}

// round the neck or over the ears
String drawWorn(MonsterFrame frame) {
  final clothes = frame.traits.clothes;
  // a tie would hang below the placard
  if (clothes == 2 && frame.traits.place == MonsterPlace.police) return '';
  return switch (clothes) {
    1 => _scarf(frame),
    2 => _tie(frame),
    3 => _medal(frame),
    5 => _headphones(frame),
    7 => _hood(frame),
    9 => _stethoscope(frame),
    _ => '',
  };
}

String _scarf(MonsterFrame frame) {
  final y = frame.neckY, half = frame.neckWidth;
  final side = frame.item == null ? 1 : -1;
  final x = 100 + side * half * .45;
  final end = pill(-8, 0, 16, 30, '{8}', 4) + line('M-3 26v7M3 26v7', '{8}', 3);
  return line(
        'M${r1(100 - half)} ${r1(y + 5)}Q100 ${r1(y + 25)} '
            '${r1(100 + half)} ${r1(y + 5)}',
        '{8}',
        14,
      ) +
      moving('t', x, y + 8, place(x, y + 6, end, turn: -6 * side)) +
      line(frame.neckline(0, 18), '{5}', 15) +
      pill(x - 9, y - 3, 18, 17, '{5}', 7) +
      line('M${r1(x - 4)} ${r1(y + 9)}l5-5', '{8}', 2.5);
}

String _tie(MonsterFrame frame) {
  final y = frame.necklaceY;
  final length = math.min(37.0, 168 - y);
  return line(frame.necklace(24), '{6}', 9) +
      place(
        100,
        y + 20,
        soft(
              'M-2 0H2L9 ${n(length - 8)} 0 ${n(length)}-9 ${n(length - 8)}z',
              '{8}',
              3,
            ) +
            fill(
              'M-1 0H1L6 ${n(length - 9)} 0 ${n(length - 2)}-7 ${n(length - 9)}z',
              '{5}',
            ),
      ) +
      soft('M94 ${n(y + 10)}h12l-3 10h-6z', '{5}', 3);
}

String _medal(MonsterFrame frame) {
  final y = frame.necklaceY;
  final chain = frame.necklace(36);
  return '${line(chain, _gold, 6)}<path d="$chain" fill="none" '
      'stroke="$goldColour" stroke-width="5" stroke-dasharray="5 2.5"/>'
      '${moving('t', 100, y + 16, pill(93, y + 17, 14, 17, _gold, 3) + pill(94, y + 17, 12, 14, goldColour, 3))}';
}

String _hood(MonsterFrame frame) {
  final y = frame.neckY;
  return line(frame.neckline(3, 24), '{8}', 22) +
      line(frame.neckline(1, 20), '{5}', 16) +
      line(frame.neckline(-8, 18), '{8}', 4) +
      moving('t', 90, y + 18, line('M88 ${n(y + 18)}v22', '{6}', 3.5)) +
      moving('t u', 112, y + 18, line('M112 ${n(y + 18)}v18', '{6}', 3.5));
}

String _stethoscope(MonsterFrame frame) {
  final y = frame.necklaceY;
  return line(frame.necklace(26), _tube, 6) +
      line('M100 ${n(y + 13)}q-2 14 8 22', _tube, 5) +
      dot(110, y + 38, 8, '#C9D2DE') +
      dot(110, y + 38, 4, '#8D98AA');
}

bool hasHeadband(MonsterFrame frame) =>
    const [MonsterHead.hat, MonsterHead.bare].contains(frame.kind.head) &&
    frame.kind.crown.isEmpty &&
    (frame.hat?.isPerched ?? true);

String _headphones(MonsterFrame frame) {
  final kind = frame.kind;
  final y = frame.hasHelmet ? 84.0 : kind.faceY;
  final half = switch (kind.eyes) {
    MonsterEyes.single => 33.0,
    MonsterEyes.stalks => 52.0,
    _ when frame.hasHelmet => 60.0,
    _ => math.max(frame.outline.widthAt(y), 35 * frame.eyeScale + 10) + 2,
  };
  final top = math.min(kind.top, y - 23);
  final band = hasHeadband(frame) && kind.brimLimit == null && !kind.hasFlower;
  if (band) frame.peak = math.min(frame.peak, top - 10);
  final arch = band
      ? line(
          'M${r1(100 - half)} ${n(y)}C${r1(100 - half)} ${r1(top - 16)} '
          '${r1(100 + half)} ${r1(top - 16)} ${r1(100 + half)} ${n(y)}',
          inkColour,
          7,
        )
      : mirrored(
          (side) => place(
            100 + side * half,
            y,
            line('M0 0Q0-18-10-20', inkColour, 6),
            side: side,
          ),
        );
  return arch +
      mirrored(
        (side) =>
            pill(100 + side * half - 11, y - 18, 22, 36, inkColour, 10) +
            pill(100 + side * (half + 4) - 7, y - 14, 14, 28, '{5}', 7) +
            line('M${r1(100 + side * (half + 6))} ${n(y - 8)}v8', '{6}', 2.5),
      );
}
