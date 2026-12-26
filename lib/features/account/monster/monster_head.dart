import 'dart:math' as math;

import 'data/monster_kind.dart';
import 'monster_frame.dart';
import 'monster_markup.dart';

const _widestHair = 1.18;

typedef MonsterHeadwear = ({String back, String crown, String shade});

// what sits on the head, and the shade it leaves there
MonsterHeadwear drawHead(MonsterFrame frame) {
  final kind = frame.kind;
  var (:back, :crown, :shade) = _hat(frame);
  if (kind.head == MonsterHead.mushroom) {
    (crown, shade) = (_mushroom, egg(100, 74, 48, 11, '{1}'));
    frame.peak = 28;
  }
  if (kind.head == MonsterHead.eggshell) {
    (crown, shade) = (_eggshell, line('M46 71Q100 78 154 71', '{1}', 12));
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
  final fit = _fit(frame, hat);
  final y = fit.y;
  if (hat.corner case (final x, final dy)) {
    frame.brimCorner = (x * fit.width, y + dy * fit.height);
  }
  if (hat.brim != null && !hat.isPerched) {
    frame.body = outline.pathBelow(y + hat.edge * fit.height);
  }
  frame.peak = math.min(
    y - hat.height * fit.height,
    kind.hasFixedPeak || hat.brim == null && frame.traits.legend == null
        ? frame.peak
        : 99,
  );
  String fitted(String body) => body.isEmpty
      ? ''
      : '<g transform="translate(100 ${r1(y)}) scale(${n(fit.width)} ${n(fit.height)})">$body</g>';
  final hair = frame.traits.legend;
  final badge = hat.badge.isEmpty
      ? ''
      : '<g transform="translate(${n(hat.badgeX)} 0) scale(${n(fit.height / fit.width)} 1)">${hat.badge}</g>';
  // tuck crests under the crown while keeping wings and side ears
  final back = hair != null && hat.fall > 0
      ? kind.hasBigEars
            ? kind.back
            : ''
      : (!kind.hasCrest && (hat.isPerched || hat.brim == null && hair == null))
      ? kind.back
      : kind.backUnderHat ?? kind.back;
  final half = outline.widthAt(y + hat.dip * fit.height) + 4;
  final shadow = y + hat.dip * fit.height - 4;
  return (
    back: back + fitted(hair?.back ?? ''),
    crown: fitted(moving(hat.isPerched ? '' : 'h', 0, 4, hat.body + badge)),
    shade: hat.isPerched || hair != null
        ? ''
        : line(
            'M${r1(100 - half)} ${r1(shadow - 6)}Q100 ${r1(shadow + 10)} '
                '${r1(100 + half)} ${r1(shadow - 6)}',
            '{1}',
            8,
          ),
  );
}

typedef _Fit = ({double y, double width, double height});

_Fit _fit(MonsterFrame frame, MonsterHat hat) {
  final kind = frame.kind, outline = frame.outline;
  final top = kind.top;
  if (hat.isPerched) {
    final y = hat.brim == null ? top : outline.heightFor(hat.brim!) - 4;
    return (y: y.clamp(top - 2, top + 9), width: .9, height: .9);
  }
  final clearance = frame.traits.clothes == 4 ? 24 : 21;
  final limit = math.min(
    kind.brimLimit ?? double.infinity,
    kind.faceY - clearance * frame.eyeScale,
  );
  if (frame.traits.legend != null) {
    final y = math.max(top + 1, limit - hat.dip);
    final half = outline.widestBetween(y, y + math.max(10, hat.fall));
    final width = ((half + 2) / 38).clamp(
      .91,
      hat.fall > 0 ? _widestHair : 1.1,
    );
    return (y: y, width: width, height: 1);
  }

  if (hat.brim == null) {
    final y = math.max(top + 3, limit - hat.dip);
    return (y: y, width: outline.widthAt(y + 4) / 36, height: 1);
  }

  // a flat forehead needs a wide band without making the hat taller
  final height = ((limit - top - 2) / (hat.dip - hat.edge)).clamp(.68, 1.0);
  final y = math.max(
    top + 1 - hat.edge * height,
    math.min(
      limit - hat.dip * height,
      outline.heightFor(hat.isSmall ? 29 : 40),
    ),
  );
  final seam = y + hat.edge * height;
  final half = outline.widestBetween(seam - .5, seam + 5);
  final width = math.max(.76, (half + 2) / hat.brim!);
  return (y: y, width: width, height: height);
}

final _mushroom =
    '<g class="h" style="transform-origin:100px 72px">'
    '${soft('M36 67C34 12 166 12 164 67 150 80 50 80 36 67z', '{5}', 6)}'
    '${fill('M34 68C60 78 140 78 166 68 160 83 40 83 34 68z', '{8}')}'
    '${egg(74, 48, 12, 9, '{6}', -18)}${egg(114, 38, 9, 7, '{6}', 14)}'
    '${egg(142, 58, 8, 9, '{6}', -24)}${egg(102, 63, 7, 5, '{6}')}</g>';

final _eggshell =
    '<g class="h" style="transform-origin:100px 80px">'
    '${soft('M48 72C48 21 152 21 152 72L139 62 126 75 113 62 100 75 87 62 74 75 61 62z', '#F1E6CF', 5)}'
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
