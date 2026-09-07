import 'dart:math' as math;

import 'data/monster_kind.dart';
import 'monster_frame.dart';
import 'monster_markup.dart';
import 'monster_place.dart';

const _prints = ['ok', 'C+', '404', 'meh', ':|', 'no.'];

// items on their way to the mouth, the arm would cross a print
const _raised = [1, 2, 3, 6, 18, 20, 21, 23];

const _gold = '#B98A1C';
const _tube = '#3B4356';

// cut from the body itself, so it always fits
String drawSuit(MonsterFrame frame) {
  if (!frame.isDressed) return '';
  final y = frame.kind.neckY;
  final area = 'M20 ${n(y + 2)}Q100 ${n(y + 26)} 180 ${n(y + 2)}V240H20z';
  final ribs = [
    for (final x in [-34, -22, -10, 2, 14, 26, 38])
      line('M${100 + x} ${r1(y + 19 - x * x / 200)}v6', '{8}', 2.2),
  ].join();
  final pocket = frame.hasHood ? line('M74 196Q100 204 126 196', '{8}', 3) : '';
  return '${fill(area, '{8}')}<g transform="translate(-5 0)">'
      '<g clip-path="url(#b)">${fill(area, '{5}')}'
      '${frame.hasHood ? '' : _print(frame)}$ribs</g></g>$pocket';
}

String _print(MonsterFrame frame) {
  final traits = frame.traits;
  if (traits.seed % 3 != 0 || _raised.contains(traits.item)) {
    return line('M20 168Q100 184 180 168', '{6}', 9) +
        line('M20 178Q100 194 180 178', '{8}', 2.5);
  }
  if (traits.hasBook ||
      traits.place == MonsterPlace.police ||
      (frame.item?.isSign ?? false)) {
    return '';
  }
  return words(_prints[traits.seed % _prints.length], 100, 187, 21, '{6}');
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
  if (frame.hasHelmet) return '';
  // a tie would hang below the placard
  if (clothes == 2 && frame.traits.place == MonsterPlace.police) return '';
  final hides = frame.hidesNeck && (clothes < 4 || clothes == 9);
  if (hides) return '';
  return switch (clothes) {
    1 => _scarf(frame),
    2 => _tie(frame),
    3 => _medal(frame),
    5 => wearsHeadphones(frame) ? _headphones(frame) : '',
    7 => _hood(frame),
    8 => line(frame.neckline(-2, 25), '{8}', 6),
    9 => _stethoscope(frame),
    _ => '',
  };
}

bool wearsHeadphones(MonsterFrame frame) =>
    frame.traits.clothes == 5 &&
    const [MonsterHead.hat, MonsterHead.bare].contains(frame.kind.head) &&
    frame.kind.crown.isEmpty &&
    (frame.hat?.isPerched ?? true);

String _scarf(MonsterFrame frame) {
  final y = frame.kind.neckY, half = frame.neckWidth;
  final x = 100 + half * .45;
  final end = pill(-8, 0, 16, 36, '{8}', 4) + line('M-3 30v8M3 30v8', '{8}', 3);
  return line(
        'M${r1(100 - half)} ${r1(y + 5)}Q100 ${r1(y + 25)} '
            '${r1(100 + half)} ${r1(y + 5)}',
        '{1}',
        14,
      ) +
      moving('t', x, y + 8, place(x, y + 6, end, turn: -6)) +
      line(frame.neckline(0, 18), '{5}', 15) +
      pill(92 + half * .45, y - 4, 17, 17, '{5}', 7);
}

String _tie(MonsterFrame frame) {
  final y = frame.kind.neckY;
  return line(frame.neckline(-1, 24), '{6}', 9) +
      soft('M95 ${n(y + 11)}h10l-2 10 6 28-9 9-9-9 6-28z', '{8}', 3) +
      soft('M96 ${n(y + 11)}h8l-2 8h-4z', '{5}', 3) +
      fill('M99 ${n(y + 20)}h2l6 28-7 8-7-8z', '{5}');
}

String _medal(MonsterFrame frame) {
  final y = frame.kind.neckY, half = frame.neckWidth - 2;
  final chain =
      'M${r1(100 - half)} ${r1(y)}Q100 ${r1(y + 36)} '
      '${r1(100 + half)} ${r1(y)}';
  return '${line(chain, _gold, 6)}<path d="$chain" fill="none" '
      'stroke="$goldColour" stroke-width="5" stroke-dasharray="5 2.5"/>'
      '${moving('t', 100, y + 16, pill(93, y + 17, 14, 17, _gold, 3) + pill(94, y + 17, 12, 14, goldColour, 3))}';
}

String _hood(MonsterFrame frame) {
  final y = frame.kind.neckY;
  return line(frame.neckline(3, 24), '{8}', 22) +
      line(frame.neckline(1, 20), '{5}', 16) +
      line(frame.neckline(-8, 18), '{8}', 4) +
      moving('t', 90, y + 18, line('M88 ${n(y + 18)}v22', '{6}', 3.5)) +
      moving('t u', 112, y + 18, line('M112 ${n(y + 18)}v18', '{6}', 3.5));
}

String _stethoscope(MonsterFrame frame) {
  final y = frame.kind.neckY;
  return line(frame.neckline(0, 26), _tube, 6) +
      line('M100 ${n(y + 13)}q-2 14 8 22', _tube, 5) +
      dot(110, y + 38, 8, '#C9D2DE') +
      dot(110, y + 38, 4, '#8D98AA');
}

String _headphones(MonsterFrame frame) {
  final y = frame.kind.faceY, top = frame.kind.top;
  final half = frame.outline.widthAt(y);
  frame.peak = math.min(frame.peak, top - 10);
  return line(
        'M${r1(100 - half)} ${n(y)}C${r1(98 - half)} ${r1(top - 26)} '
        '${r1(102 + half)} ${r1(top - 26)} ${r1(100 + half)} ${n(y)}',
        inkColour,
        7,
      ) +
      mirrored(
        (side) =>
            pill(100 + side * half - 10, y - 18, 20, 36, inkColour, 9) +
            pill(100 + side * (half + 4) - 6, y - 14, 12, 28, '{5}', 6),
      );
}
