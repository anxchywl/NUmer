import 'dart:math' as math;

import 'monster_arms.dart';
import 'monster_carry.dart';
import 'monster_clothes.dart';
import 'monster_eyes.dart';
import 'monster_frame.dart';
import 'monster_head.dart';
import 'monster_markup.dart';
import 'monster_mouth.dart';
import 'monster_place.dart';
import 'monster_scene_events.dart';
import 'monster_traits.dart';

const _tilts = [0, -3, 3, 0];
const _lineWidth = 4.2;

// the figure on a 200 by 200 field, `body` is what the clip b cuts to
typedef MonsterMarkup = ({String figure, String body});

MonsterMarkup buildMonster(MonsterTraits traits, {required bool isLive}) {
  final frame = MonsterFrame(traits, isLive: isLive);
  final head = drawHead(frame);
  final worn = drawWorn(frame);
  if (frame.hasHelmet) frame.peak = 22;
  final front = drawFront(frame);
  final event = drawEvent(frame);
  final mouth = drawMouth(frame, event.act ?? front.act);
  final body = _body(frame, head, drawSuit(frame));
  final face = _face(frame, event, mouth.lips);
  // headphones push a perched hat off
  final crown = wearsHeadphones(frame) && frame.hat != null ? '' : head.crown;
  final figure =
      '$body${outlined(worn)}${outlined(_neck(frame))}<g>${mouth.nod}$face</g>${outlined(crown)}'
      '${frame.hasHelmet ? _helmet : ''}${front.body}${mouth.overCup}';
  final (:back, front: over) = drawSurroundings(frame);
  final world = event.isLight ? event.world : outlined(event.world);
  return (
    figure: back + _posed(frame, event.nudge, figure) + world + over,
    body: frame.outline.path,
  );
}

String _posed(MonsterFrame frame, String nudge, String figure) {
  // tall ones shrink until the ears fit
  final fit = math.min(
    1.0,
    roomOf(frame.traits.place) / (194 - math.min(frame.peak, 40)),
  );
  final x = frame.item == null ? 100 : 92;
  final size = n((fit * 1000 + 0.5).floor() / 1000);
  final field =
      'translate(${r1(x - 100 * fit)} ${r1(200 - 200 * fit)}) '
      'scale($size) rotate(${_tilts[frame.traits.tilt]} 100 200)';
  return '<g transform="$field"><g transform="translate(100 200)"><g>$nudge'
      '<g transform="translate(-100 -200)"><g class="f">$figure</g></g></g>'
      '</g></g>';
}

String _body(MonsterFrame frame, MonsterHeadwear head, String suit) {
  final d = frame.outline.path;
  return '${outlined(head.back)}<path d="$d" fill="$inkColour" '
      'stroke="$inkColour" stroke-width="$_lineWidth" '
      'stroke-linejoin="round"/>${fill(d, '{1}')}<g clip-path="url(#b)">'
      '<path d="$d" fill="{0}" transform="translate(-3.5 -2)"/>'
      '${drawMarks(frame)}${frame.kind.front}${head.shade}${_fur(frame)}'
      '<path d="${frame.neckline(4, 20)}" fill="none" stroke="#14101F" '
      'stroke-opacity=".16" stroke-width="13"/>$suit</g>';
}

String _fur(MonsterFrame frame) {
  if (frame.kind.isPlain || frame.hasHelmet) return '';
  return [
    for (final (side, down) in [(-.84, 0), (.7, 4), (-.74, 11), (.62, 14)])
      () {
        final y = frame.mouthY + down;
        final x = 100 + side * frame.outline.widthAt(y);
        return line(
          'M${r1(x - 3)} ${r1(y)}l3 5M${r1(x + 3)} ${r1(y + 1)}l2 4',
          '{1}',
          2.2,
        );
      }(),
  ].join();
}

String _face(MonsterFrame frame, MonsterEvent event, String lips) {
  final watchesHand = frame.isLive && frame.item != null && reachesFace(frame);
  final gaze = watchesHand ? _towardsHand(frame) : event.gaze;
  final eyes = drawEyes(frame, event, gaze);
  final legend = frame.traits.legend;
  if (legend == null) return lips + eyes + outlined(frame.kind.over);
  String atEyes(String body) =>
      place(100, frame.kind.faceY, body, scale: frame.eyeScale);
  String atLips(String body) =>
      place(100, frame.lipY, body, scale: frame.mouthSize);
  return '${atEyes(legend.paint)}${atLips(legend.underLip)}$lips'
      '${outlined(atLips(legend.lip))}$eyes${atEyes(legend.over)}'
      '${outlined(frame.kind.over)}';
}

String _neck(MonsterFrame frame) => place(
  100,
  frame.kind.neckY,
  frame.traits.legend?.neck ?? '',
  scale: frame.neckWidth / 46,
);

String _towardsHand(MonsterFrame frame) {
  const away = '0 0';
  final there = frame.traits.item == 7 ? '1 0' : '1.5 3';
  return frame.clock.transform('translate', carryTimes, [
    ...[away, away, away],
    ...List.filled(8, there),
    ...[away, away],
  ]);
}

final _helmet =
    '<circle cx="100" cy="82" r="59" fill="#FFF" fill-opacity=".14" '
    'stroke="#F6EBD6" stroke-width="5"/>'
    '${line('M58 66Q64 46 82 38', '#F6EBD6', 5)}'
    '${outlined(pill(58, 132, 84, 13, '{8}', 6.5) + pill(58, 130, 84, 11, '{5}', 5.5))}';
