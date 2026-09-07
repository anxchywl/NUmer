import 'dart:math' as math;

import 'data/monster_kind.dart';
import 'monster_frame.dart';
import 'monster_markup.dart';

typedef MonsterHeadwear = ({String back, String crown, String shade});

// what sits on the head, and the shade it leaves there
MonsterHeadwear drawHead(MonsterFrame frame) {
  final kind = frame.kind;
  var (:back, :crown, :shade) = _hat(frame);
  if (kind.head == MonsterHead.mushroom) {
    (crown, shade) = (_mushroom, egg(100, 80, 48, 13, '{1}'));
    frame.peak = 28;
  }
  if (kind.head == MonsterHead.eggshell) {
    (crown, shade) = (_eggshell, line('M46 84Q100 92 154 84', '{1}', 12));
    frame.peak = 32;
  }
  if (kind.crown.isNotEmpty) {
    crown = moving(
      't u',
      100,
      kind.top + 6,
      place(100, kind.top + 4, kind.crown),
    );
  }
  if (kind.hasFlower && frame.hat == null) {
    crown = _flower;
    frame.peak = 18;
  }
  return (back: back, crown: crown, shade: shade);
}

MonsterHeadwear _hat(MonsterFrame frame) {
  final kind = frame.kind, hat = frame.hat, outline = frame.outline;
  if (hat == null) return (back: kind.back, crown: '', shade: '');
  final lid = kind.faceY - 15 * frame.eyeScale - hat.dip;
  final y = hat.isPerched
      ? kind.top - 1
      : math.max(
          kind.top + 1,
          math.min(lid, outline.heightFor(hat.isSmall ? 24 : 37)),
        );
  final half = math.max(17.0, outline.widthAt(y));
  final size = hat.isPerched
      ? .9
      : hat.isSmall
      ? .82
      : math.min(1, (half + 2) / 38);
  frame.peak = math.min(
    y - hat.height * size,
    kind.hasFixedPeak ? frame.peak : 99,
  );
  return (
    back:
        (kind.backUnderHat ?? kind.back) +
        place(100, y, frame.traits.legend?.back ?? '', scale: size),
    crown: place(
      100,
      y,
      moving(hat.isPerched ? '' : 'h', 0, 4, hat.body),
      scale: size,
    ),
    shade: hat.isPerched
        ? ''
        : line(
            'M${r1(100 - half - 4)} ${r1(y + 8 * size)}'
                'Q100 ${r1(y + 26 * size)} '
                '${r1(100 + half + 4)} ${r1(y + 8 * size)}',
            '{1}',
            10 * size,
          ),
  );
}

final _mushroom =
    '<g class="h" style="transform-origin:100px 78px">'
    '${soft('M36 72C34 14 166 14 164 72 150 86 50 86 36 72z', '{5}', 6)}'
    '${fill('M34 73C60 84 140 84 166 73 160 90 40 90 34 73z', '{8}')}'
    '${egg(74, 48, 12, 9, '{6}', -18)}${egg(114, 38, 9, 7, '{6}', 14)}'
    '${egg(142, 58, 8, 9, '{6}', -24)}${egg(102, 63, 7, 5, '{6}')}</g>';

final _eggshell =
    '<g class="h" style="transform-origin:100px 80px">'
    '${soft('M48 78C48 22 152 22 152 78L138 68 124 82 110 68 95 83 80 68 64 82z', '#F1E6CF', 5)}'
    '${line('M118 40Q134 48 138 60', whiteColour, 5)}'
    '${egg(72, 54, 4, 3, '#CDB890')}${egg(98, 44, 3, 2.5, '#CDB890')}</g>';

final _flower = moving(
  't',
  100,
  44,
  [
    for (final turn in [0, 72, 144, 216, 288])
      place(108, 36, egg(0, -10, 7, 9, '{5}'), turn: turn),
    dot(108, 36, 6, '{6}'),
  ].join(),
);
