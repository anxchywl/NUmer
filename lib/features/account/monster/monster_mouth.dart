import 'data/monster_faces.dart';
import 'data/monster_kind.dart';
import 'monster_arms.dart';
import 'monster_carry.dart';
import 'monster_clock.dart';
import 'monster_frame.dart';
import 'monster_markup.dart';
import 'monster_night.dart';
import 'monster_place.dart';
import 'monster_shower.dart';

const _tooth = '#FBF7EE';

// the mouth, and the lip that comes over the rim of a cup
typedef MonsterMouth = ({String lips, String overCup, String nod});

MonsterMouth drawMouth(MonsterFrame frame, MonsterAct? act) {
  final lips = switch (frame.kind.lips) {
    MonsterLips.trunk => _trunk(frame),
    MonsterLips.tentacles => _tentacles(frame),
    MonsterLips.beak => _beak(frame),
    MonsterLips.tusks => _tusks(frame),
    MonsterLips.mouth => null,
  };
  if (lips != null) return (lips: lips, overCup: '', nod: '');
  final nose = frame.kind.hasNose
      ? egg(100, frame.mouthY - 6, 7, 4.5, '{3}')
      : '';
  final usual = _at(frame, switch (frame.traits.place) {
    MonsterPlace.shower => singing(isLive: frame.isLive),
    MonsterPlace.night => snoring(isLive: frame.isLive),
    _ => frame.traits.mouthBody,
  });
  final action = frame.isLive && act != null ? _actions(frame, act) : null;
  if (action == null) return (lips: '$nose$usual', overCup: '', nod: '');
  final (:from, :to, :body, :lip) = action;
  final clock = frame.clock;
  final shown = clock.visible(from, to, isInside: true);
  final nod = frame.item == null ? '' : _nod(frame, act!);
  return (
    lips:
        '$nose<g>${clock.visible(from, to, isInside: false)}$usual</g>'
        '<g opacity="0">$shown${_at(frame, body)}</g>',
    overCup: lip.isEmpty
        ? ''
        : '<g opacity="0">$shown<g>${_nod(frame, act!)}${_at(frame, lip)}'
              '</g></g>',
    nod: nod,
  );
}

String _at(MonsterFrame frame, String body) =>
    place(100, frame.lipY, body, scale: frame.mouthSize);

String _nod(MonsterFrame frame, MonsterAct act) => frame.clock.transform(
  'translate',
  carryTimes,
  act == MonsterAct.sip
      ? carrySteps('0 0', '0 0', '0 -1', '0 -2', '0 -4.5', '0 -3')
      : carrySteps('0 0', '0 0', '0 1', '0 3', '0 3', '0 4'),
);

typedef _Action = ({num from, num to, String body, String lip});

_Action _actions(MonsterFrame frame, MonsterAct act) => switch (act) {
  MonsterAct.sip => (
    from: .5,
    to: .83,
    body: '',
    lip: soft('M-9 1Q0-6 9 1 0-3-9 1z', '{1}', 3),
  ),
  MonsterAct.suck => (
    from: .51,
    to: .81,
    body:
        '<g>${loop('scale', '1 1;.8 .86;1 1', .35)}'
        '${egg(-1, 2, 9, 8, '{1}')}${egg(-1, 2, 5, 4.5, inkColour)}</g>'
        '${line('M-19-2q4 4 0 9M17-2q-4 4 0 9', '{1}', 3)}',
    lip: soft('M-7-1Q0-7 7-1 0-4-7-1z', '{1}', 3),
  ),
  MonsterAct.lick => (
    from: .52,
    to: .82,
    body:
        '${egg(0, 3, 13, 9, inkColour)}<g>'
        '${loop('translate', '0 0;4 -5;0 0', .7)}'
        '${soft('M-4 5C-2 14 12 16 13 4 9-1 0-1-4 5z', pinkColour, 3)}</g>',
    lip: '',
  ),
  MonsterAct.chew => (from: .48, to: .97, body: _chewing(frame), lip: ''),
  MonsterAct.gasp => (
    from: .555,
    to: .69,
    body: egg(0, 4, 7, 8, inkColour),
    lip: '',
  ),
  MonsterAct.yawn => (from: .5, to: .75, body: _yawning(frame), lip: ''),
};

String _chewing(MonsterFrame frame) {
  final clock = frame.clock;
  return '<g>${clock.visible(.48, .6, isInside: true)}'
      '${egg(1, 5, 15, 13, inkColour)}${pill(-9, -5, 20, 5, _tooth, 2)}</g>'
      '<g opacity="0">${clock.visible(.6, .97, isInside: true)}'
      '<g>${loop('scale', '1 1;.8 1.25;1 1', .42)}'
      '${egg(0, 4, 14, 7, '{1}')}${line('M-10 3Q0 7 11 2', inkColour, 4.5)}'
      '</g></g>';
}

String _yawning(MonsterFrame frame) {
  final open = frame.clock.transform(
    'scale',
    const [0, .5, .58, .69, .75, 1],
    const ['.3 .3', '.3 .3', '1 1.1', '1.05 1.15', '.4 .3', '.3 .3'],
  );
  return '<g>$open${egg(0, 6, 14, 17, inkColour)}'
      '${egg(0, 16, 8, 6, pinkColour)}</g>';
}

String _trunk(MonsterFrame frame) {
  final mouth = frame.traits.isTired
      ? line('M74 112Q82 122 92 118', inkColour, 3)
      : fill('M66 108Q80 116 92 114 92 132 82 130 70 126 66 108z', inkColour) +
            egg(82, 125, 6, 4, pinkColour);
  final trunk =
      line(
        'M101 98C102 122 98 138 114 142 126 143 128 134 126 128',
        '{1}',
        21,
      ) +
      line(
        'M100 97C101 121 97 136 113 140 125 141 127 132 125 126',
        '{0}',
        17.5,
      ) +
      line('M94 110h9M94 120h9M96 130l8-3', '{1}', 3);
  return mouth + outlined(moving('t', 100, 98, trunk));
}

String _tentacles(MonsterFrame frame) {
  final y = frame.mouthY;
  final arms = [
    for (final (i, x) in [-24, 22, -9, 8].indexed)
      () {
        final d =
            'M${100 + x} ${n(y)}C${n(96 + x * 1.2)} ${n(y + 18)} '
            '${n(106 + x * 1.3)} ${n(y + 24)} '
            '${n(100 + x * 1.7)} ${n(y + (i > 1 ? 38 : 28))}';
        return moving(
          i.isOdd ? 't' : 't u',
          100 + x,
          y,
          line(d, '{1}', 14) + line(d, '{0}', 10.5),
        );
      }(),
  ].join();
  return outlined(arms) +
      egg(100, y - 2, 33, 11, '{0}') +
      dot(92, y - 5, 2.2, '{3}') +
      dot(108, y - 5, 2.2, '{3}');
}

String _beak(MonsterFrame frame) {
  final isTired = frame.traits.isTired;
  final isOpen = !isTired || frame.traits.mouth.isOdd;
  final beak =
      (isOpen ? fill('M-9 5Q0 24 9 5z', '#D97A12') : '') +
      soft('M-11 0Q0-10 11 0 5 10 0 12-5 10-11 0z', '#FFA62B', 3);
  final cheeks = isTired
      ? ''
      : line('M-13-3q-6-1-8-6M13-3q6-1 8-6', inkColour, 3);
  return place(100, frame.mouthY - 4, outlined(beak) + cheeks);
}

String _tusks(MonsterFrame frame) {
  final y = frame.mouthY;
  final smile = frame.traits.isTired
      ? ''
      : place(100, y + 12, tuskMouth, scale: 1.15);
  return smile +
      mirrored(
        (side) => soft(
          'M${100 + side * 10 - 5} ${n(y + 6)}h10l${-(5 - side)} 19z',
          '#F1E6CF',
          4,
        ),
      ) +
      mirrored(
        (side) =>
            egg(100 + side * 13, y + 2, 16, 11, '{2}') +
            dot(100 + side * 10, y, 1.6, '{3}') +
            dot(100 + side * 17, y + 3, 1.6, '{3}'),
      ) +
      egg(100, y - 7, 8, 5.5, '{3}');
}
