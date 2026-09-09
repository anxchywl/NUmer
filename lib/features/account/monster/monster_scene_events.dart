import 'dart:math' as math;

import 'monster_arms.dart';
import 'monster_clock.dart';
import 'monster_clothes.dart';
import 'monster_desk.dart';
import 'monster_frame.dart';
import 'monster_markup.dart';
import 'monster_night.dart';
import 'monster_place.dart';
import 'monster_shower.dart';

const _paper = '#F6F1E4';

// now and then something happens to them
class MonsterEvent {
  const MonsterEvent({
    this.world = '',
    this.nudge = '',
    this.gaze = '',
    this.squint = '',
    this.closesEyes = false,
    this.isLight = false,
    this.act,
  });

  final String world;

  // moves the whole body
  final String nudge;
  final String gaze;
  final String squint;
  final bool closesEyes;

  // light has no outline
  final bool isLight;
  final MonsterAct? act;
}

MonsterEvent drawEvent(MonsterFrame frame) {
  final traits = frame.traits;
  if (frame.isLive) {
    final own = switch (traits.place) {
      MonsterPlace.shower => MonsterEvent(world: _music.world, nudge: swaying),
      MonsterPlace.night => MonsterEvent(world: snores, nudge: breathing),
      MonsterPlace.desk => MonsterEvent(
        world: drawThoughts(frame),
        gaze: readingGaze,
      ),
      _ => null,
    };
    if (own != null) return own;
  }
  if (!frame.isLive ||
      frame.item != null ||
      traits.legend != null ||
      traits.place != MonsterPlace.none) {
    return const MonsterEvent();
  }
  if (traits.hasBook) return _yawn(frame);
  if (traits.clothes == 5) {
    return wearsHeadphones(frame) ? _music : _apple(frame);
  }
  if (!traits.isBare || frame.kind.isBusy) return _yawn(frame);
  return switch (traits.seed % 8) {
    0 => _apple(frame),
    1 => _yawn(frame),
    2 => _paperPlane(frame),
    3 => _rain(frame),
    4 => _music,
    5 => _laser(frame),
    6 => _loading(frame),
    _ => _fire(frame),
  };
}

double _topOf(MonsterFrame frame) => math.max(4, frame.peak + 6);

MonsterEvent _apple(MonsterFrame frame) {
  const times = [0, .5, .56, .61, .69, 1];
  final clock = frame.clock, top = _topOf(frame);
  final fall = clock.transform('translate', times, [
    ...['100 -40', '100 -40', '100 ${n(top)}', '122 ${n(top - 22)}'],
    ...['176 240', '176 240'],
  ], ease: '.4 0 .9 .6');
  final roll = clock.transform('rotate', times, const [
    ...['0', '0', '20', '90', '260', '260'],
  ]);
  return MonsterEvent(
    world:
        '<g transform="translate(100 -40)">$fall<g>$roll'
        '${dot(-4, 0, 11, '#C8403F')}${dot(4, 0, 11, '#C8403F')}'
        '${line('M0-9Q1-15 5-18', '#5B3A22', 3)}'
        '${egg(9, -15, 6, 3, '#5E9A52', -20)}</g></g>',
    nudge: clock.transform('scale', times, const [
      ...['1 1', '1 1', '1.05 .9', '.985 1.03', '1 1', '1 1'],
    ]),
    squint: clock.transform(
      'scale',
      const [
        ...[0, .555, .56, .66, .69, 1],
      ],
      const ['1 1', '1 1', '1 .14', '1 .14', '1 1', '1 1'],
    ),
    act: MonsterAct.gasp,
  );
}

MonsterEvent _yawn(MonsterFrame frame) => MonsterEvent(
  closesEyes: true,
  squint: frame.clock.transform(
    'scale',
    const [0, .5, .56, .565, .7, .705, .76, 1],
    const ['1 1', '1 1', '1 .12', '1 0', '1 0', '1 .12', '1 1', '1 1'],
  ),
  act: MonsterAct.yawn,
);

MonsterEvent _paperPlane(MonsterFrame frame) {
  const times = [0, .45, .55, .65, .75, 1];
  final fly = frame.clock.transform('translate', times, const [
    ...['-40 44', '-40 44', '60 22', '130 40', '250 10', '250 10'],
  ], ease: '.3 .3 .7 .7');
  final plane =
      soft('M-18-8L20-4-8 10-6 2z', _paper, 3) +
      fill('M-18-8L20-4-6 2z', '#CFC7B4');
  return MonsterEvent(
    world:
        '<g transform="translate(-40 40)">$fly${place(0, 0, plane, turn: 6)}'
        '</g>',
    gaze: frame.clock.transform('translate', times, const [
      ...['0 0', '0 0', '-3 -2', '2 -2', '4 -1', '0 0'],
    ]),
  );
}

MonsterEvent _rain(MonsterFrame frame) {
  const times = [0, .42, .52, .74, .84, 1];
  final clock = frame.clock, top = _topOf(frame);
  final drops = [
    for (final (i, x) in [-20, -4, 12].indexed)
      '<g>${loop('translate', '0 0;-4 ${n(top + 4)}', .5, i * .17)}'
          '${line('M$x 14l-2 9', '#5F8FC0', 3.5)}</g>',
  ].join();
  final cloud =
      dot(-18, 4, 13, '#7C8499') +
      dot(16, 5, 12, '#7C8499') +
      dot(-3, -4, 17, '#8F97AB') +
      pill(-30, 3, 58, 15, '#8F97AB', 7.5);
  final drift = clock.transform('translate', times, const [
    ...['-60 24', '-60 24', '100 24', '100 24', '270 24', '270 24'],
  ]);
  return MonsterEvent(
    world:
        '<g transform="translate(-60 24)">$drift<g opacity="0">'
        '${clock.visible(.53, .73, isInside: true)}$drops</g>$cloud</g>',
    gaze: clock.transform('translate', times, const [
      ...['0 0', '0 0', '0 -4', '0 -4', '3 -2', '0 0'],
    ]),
  );
}

final _music = MonsterEvent(
  world: [
    for (final (i, (x, y, phase)) in [
      (34, 78, 0),
      (166, 62, 1.2),
      (46, 50, 2.3),
    ].indexed)
      '<g opacity="0"><animate attributeName="opacity" values="0;1;1;0" '
          'dur="3.5s" begin="-${n(phase)}s" repeatCount="indefinite"/>'
          '<animateTransform attributeName="transform" type="translate" '
          'values="$x ${y + 14};${x + 4} ${y + 4};${x - 3} ${y - 8};'
          '$x ${y - 20}" dur="3.5s" begin="-${n(phase)}s" '
          'repeatCount="indefinite"/>${egg(0, 8, 5.5, 4.2, '{5}', -20)}'
          '${line(i.isOdd ? 'M5 7V-9L14-5' : 'M5 7V-9', '{5}', 3)}</g>',
  ].join(),
);

MonsterEvent _laser(MonsterFrame frame) {
  final clock = frame.clock, y = frame.kind.faceY;
  final spot = clock.transform(
    'translate',
    const [0, .4, .5, .56, .68, .72, 1],
    [
      ...['170 170', '170 170', '128 120', '100 ${n(y - 32)}'],
      ...['102 ${n(y - 30)}', '99 ${n(y - 33)}', '99 ${n(y - 33)}'],
    ],
  );
  return MonsterEvent(
    isLight: true,
    world:
        '<g opacity="0">${clock.visible(.4, .8, isInside: true)}<g>$spot'
        '${dot(0, 0, 7, 'rgba(255,40,50,.3)')}${dot(0, 0, 3.5, '#FF2B36')}'
        '</g></g>',
    gaze: clock.transform(
      'translate',
      const [0, .5, .57, .78, .84, 1],
      const ['0 0', '2 2', '0 -5', '0 -5', '0 0', '0 0'],
    ),
  );
}

MonsterEvent _loading(MonsterFrame frame) {
  final spokes = [
    for (var i = 0; i < 8; i++)
      place(
        0,
        0,
        '<rect x="-1.7" y="-12" width="3.4" height="7" rx="1.7" '
        'fill="#FBF7EE"><animate attributeName="opacity" values="1;.2" '
        'dur=".8s" begin="-${n((7 - i) / 10)}s" '
        'repeatCount="indefinite"/></rect>',
        turn: i * 45,
      ),
  ].join();
  return MonsterEvent(
    isLight: true,
    world:
        '<g opacity="0">${frame.clock.visible(.4, .85, isInside: true)}'
        '${place(100, math.max(16, frame.peak - 12), spokes)}</g>',
  );
}

MonsterEvent _fire(MonsterFrame frame) {
  final flame =
      soft(
        'M-19 0C-24-22-8-28-9-50 4-42 7-32 8-26 11-29 12-33 12-37 '
            '22-24 23-10 18 0z',
        '#E2682F',
        4,
      ) +
      soft('M-9 0C-12-12-2-16-2-27 8-18 12-8 9 0z', '#F3BE45', 3);
  final flames = [
    for (final (i, (x, size)) in [
      (34, 1),
      (62, .7),
      (140, .8),
      (168, 1.1),
      (100, .6),
    ].indexed)
      place(
        x,
        206,
        '<g>${loop('scale', '1 1;.9 1.18;1.05 .92;1 1', .5 + i * .07)}'
        '$flame</g>',
        scale: size,
      ),
  ].join();
  final rise = frame.clock.transform(
    'translate',
    const [0, .42, .52, .8, .9, 1],
    const ['0 80', '0 80', '0 0', '0 0', '0 80', '0 80'],
  );
  return MonsterEvent(world: '<g>$rise$flames</g>');
}
