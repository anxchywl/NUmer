import 'dart:math' as math;

import 'data/monster_kind.dart';
import 'monster_arms.dart';
import 'monster_frame.dart';
import 'monster_hand.dart';
import 'monster_markup.dart';
import 'monster_place.dart';

// the middle of the board and what is left between its edges
const _signMiddle = -51.5;
const _signRoom = 44;

typedef _Spot = (double x, double y);

// rest, a small dip, up in an arc, at the mouth, twice a sip, back, settle
const carryTimes = [
  ...[0, .38, .42, .48, .54, .6, .65, .7, .75, .8, .87, .92, 1],
];

// one value per moment above
List<T> carrySteps<T>(T rest, T dip, T mid, T there, T tip, T up, [T? settle]) {
  return [
    ...[rest, rest, dip, mid, there, tip, up, tip, up, there, mid],
    ...[settle ?? dip, rest],
  ];
}

// where the hand goes and how the thing leans once it gets there
({_Spot at, double lean})? _goalOf(MonsterFrame frame) {
  if (frame.hasHelmet) return null;
  // only the magnifier can reach past a trunk or a beak
  if (!frame.canChew && frame.traits.item != 7) return null;
  final y = frame.lipY;
  return switch (frame.traits.item) {
    1 => (at: (127, y + 21), lean: -3),
    2 => (at: (118, y + 50), lean: 4),
    3 => (at: (110, y + 41), lean: -14),
    5 => (at: (123, y + 37), lean: -12),
    6 => (at: (119, y + 49), lean: -24),
    7 => (
      at: (
        100 + frame.lenses.last[0] * frame.eyeScale,
        frame.kind.faceY + frame.lenses.last[1] * frame.eyeScale + 36,
      ),
      lean: 0,
    ),
    18 || 21 || 23 => (at: (118, y + 44), lean: -22),
    24 || 28 when frame.traits.place == MonsterPlace.shower => (
      at: (129, y + 48),
      lean: -26,
    ),
    20 => (at: (118, y + 42), lean: -14),
    _ => null,
  };
}

bool reachesFace(MonsterFrame frame) => _goalOf(frame) != null;

MonsterFront drawCarry(MonsterFrame frame, MonsterArms arms, MonsterItem item) {
  final id = frame.traits.item, clock = frame.clock, isLive = frame.isLive;
  final goal = _goalOf(frame);
  final rest = _restOf(frame, item);
  final lean = goal?.lean ?? item.tilt - 2;
  final path = _path(frame, item, rest, goal?.at);
  final inward = goal == null
      ? 0.0
      : .6 + math.max(0, 1 - (goal.at.$1 - 100).abs() / 60) * .4;
  final poses = _poses(frame, path, inward);
  final spots = [for (final (x, y) in path) '${r1(x)} ${r1(y)}'];
  final tipped = goal == null
      ? lean + 3
      : lean - (id == 1 ? 2 : (id == 3 ? -9 : 3));
  final act = goal == null || !frame.canChew ? null : _actOf(id, item);
  final joins = goal != null && frame.canChew;

  var thing = _thing(frame, item, isEaten: isLive && joins);
  final offset = item.offset != 0
      ? item.offset
      : item.grip == MonsterGrip.cup
      ? item.half + 1
      : 0;
  if (offset != 0) thing = place(-offset, 0, thing);
  final motion = isLive ? clock.values('d', carryTimes, _spread(poses)) : '';
  final moves = isLive
      ? clock.transform('translate', carryTimes, _spread(spots))
      : '';
  final turns = isLive
      ? clock.transform('rotate', carryTimes, [
          for (final turn in carrySteps<num>(
            item.tilt,
            item.tilt - 1,
            item.tilt + (goal == null ? 1 : 5),
            lean,
            tipped,
            lean,
            item.tilt + 1,
          ))
            n(turn),
        ])
      : '';
  final body =
      '${arms.hanging(-1)}${arms.limb(1, poses.first, motion)}'
      '<g transform="translate(${spots.first})">$moves'
      '<g transform="rotate(${n(item.tilt)})">$turns'
      '${outlined(thing)}${drawGrip(item)}</g></g>';
  return (body: body, act: act);
}

List<T> _spread<T>(List<T> p) =>
    carrySteps(p[0], p[1], p[2], p[3], p[4], p[5], p[6]);

MonsterAct? _actOf(int id, MonsterItem item) => item.isBitten
    ? MonsterAct.chew
    : switch (id) {
        1 => MonsterAct.sip,
        2 => MonsterAct.suck,
        3 => MonsterAct.lick,
        _ => null,
      };

_Spot _restOf(MonsterFrame frame, MonsterItem item) {
  // long handles need room below the fist and wide tops need room beside it
  final besidePads = item.isSign && frame.traits.clothes == 5;
  final y = besidePads ? 150.0 : math.min(frame.shoulderY, 145.0) - item.lift;
  final reach = frame.outline.widestBetween(y - 48, y) + item.half + 12;
  final x = switch (frame.traits.item) {
    1 => 176.0,
    2 || 4 || 22 => 171.0,
    7 || 20 || 27 => 160.0,
    9 || 15 => 166.0,
    12 || 26 => 163.0,
    11 || 16 => 162.0,
    _ => (100 + reach).clamp(160.0, 165.0),
  };
  return (x, y);
}

List<_Spot> _path(MonsterFrame frame, MonsterItem item, _Spot rest, _Spot? at) {
  // a gesture beside the cheek must not swing a sign across the eyes
  if (at == null) {
    final (x, y) = rest;
    return [
      rest,
      (x, y + 2),
      (x + 1, y - 2),
      (x, y - 5),
      (x - 1, y - 7),
      (x, y - 4),
      (x, y + 1),
    ];
  }
  final (x, y) = at;
  final nudges = item.isBitten
      ? const [0.0, 9.0, 9.0]
      : switch (frame.traits.item) {
          1 => const [-2.0, -4.5, -3.0],
          2 => const [3.0, 3.0, 4.0],
          3 => const [0.0, 2.0, -2.0],
          _ => const [0.0, -1.0, 1.0],
        };
  final aside = item.isBitten ? 8 : 0;
  return [
    rest,
    (rest.$1 + 1, rest.$2 + 4),
    ((rest.$1 + x) / 2 + 9, (rest.$2 + y) / 2 + 3),
    (x, y + nudges[0]),
    (x + aside, y + nudges[1]),
    (x + aside, y + nudges[2]),
    (rest.$1, rest.$2 + 3),
  ];
}

// the arm for every spot, turned inwards the closer it is to the face
List<String> _poses(MonsterFrame frame, List<_Spot> path, double inward) {
  final x = 100 + frame.shoulder, y = frame.shoulderY;
  final turns = [0, 0, inward * .45, inward, inward, inward, 0];
  return [
    for (final (i, (handX, handY)) in path.indexed)
      'M${r1(x)} ${r1(y)}'
          'C${r1(x + 8 + turns[i] * 24)} ${r1(y + 26 - turns[i] * 4)} '
          '${r1(handX - 12 + turns[i] * 48)} '
          '${r1(handY + 34 - turns[i] * 14)} '
          '${r1(handX + 2)} ${r1(handY + 2)}',
  ];
}

String _thing(MonsterFrame frame, MonsterItem item, {required bool isEaten}) {
  final id = frame.traits.item, clock = frame.clock;
  var body = item.body;
  if (item.hasWords) {
    final sign = frame.traits.sign, isLong = sign.length > 3;
    body += words(
      sign,
      -2,
      _signMiddle,
      isLong ? 17.5 : 23,
      inkColour,
      room: _signRoom,
    );
  }
  if (item.isSign) {
    // slide the board down the handle to leave space for the ear pad
    final handle =
        pill(-3, -34, 6, 51, '#9A6A41', 2) + pill(1, -34, 2, 51, '#7B5230', 0);
    final board = place(0, frame.traits.clothes == 5 ? 17 : 0, body);
    body = place(0, 0, handle + board, scale: .9);
  }
  if (item.isBitten) {
    body = body
        .replaceFirst(
          '@BITE@',
          isEaten ? clock.visible(.59, .999, isInside: false) : '',
        )
        .replaceFirst(
          '@LEFT@',
          isEaten ? clock.visible(.59, .999, isInside: true) : '',
        );
  }
  if (id == 2 && isEaten) body += _risingTea(frame);
  if (id == 1) body = _mug(frame, body, isEaten: isEaten);
  return body;
}

String _risingTea(MonsterFrame frame) =>
    '<path d="M-3-24L-8-47" fill="none" stroke="#6B4630" stroke-width="2.6" '
    'stroke-linecap="round" stroke-dasharray="5 5" opacity="0">'
    '${frame.clock.visible(.55, .77, isInside: true)}'
    '<animate attributeName="stroke-dashoffset" values="10;0" dur=".35s" '
    'repeatCount="indefinite"/></path>';

// the rim closes and the bottom shows while the mug is tipped
String _mug(MonsterFrame frame, String body, {required bool isEaten}) {
  final clock = frame.clock;
  String squash(List<String> steps) => isEaten
      ? clock.transform('scale', carryTimes, _spread([...steps, steps[1]]))
      : '';
  final steam = frame.isLive ? clock.visible(.42, .92, isInside: false) : '';
  return body
      .replaceFirst('<g class="j4">', '<g>$steam')
      .replaceFirst(
        '@F@',
        squash(['1 1', '1 1', '1.03 .98', '1.08 .95', '1.12 .8', '1.12 .84']),
      )
      .replaceFirst(
        '@G@',
        squash(['1 0', '1 0', '1 0', '1 .25', '1 1', '1 .85']),
      )
      .replaceFirst(
        '@R@',
        squash(['1 1', '1 1', '1 .6', '1.08 .15', '1.12 0', '1.12 0']),
      );
}
