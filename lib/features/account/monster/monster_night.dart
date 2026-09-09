import 'data/monster_kind.dart';
import 'monster_clock.dart';
import 'monster_frame.dart';
import 'monster_markup.dart';

const nightColour = '#28315C';
const _linen = '#F6F1E4';
const _moon = '#F9E2A0';
const _bubble = 'rgba(190,226,247,.75)';

const nightcap = MonsterHat(
  height: 40,
  dip: 5,
  brim: 40,
  body:
      '<path d="M-37 2C-36-26-14-44 12-40 40-36 60-18 62 14 52 2 44-4 36-6L37 2z" fill="{5}" stroke="{5}" stroke-width="4" stroke-linejoin="round"/><path d="M-39 1Q0 13 39 1" fill="none" stroke="#FBF7EE" stroke-width="13" stroke-linecap="round"/><circle cx="62" cy="20" r="9" fill="#FBF7EE"/>',
);

const _lid =
    'fill="none" stroke="$inkColour" stroke-width="3.8" '
    'stroke-linecap="round"';

// both lids are down, whatever eyes there are
MonsterLook sleepingLook(MonsterEyes eyes) => MonsterLook(
  isStill: true,
  body: switch (eyes) {
    MonsterEyes.pair => '<path d="M-30 1Q-18 13-6 1M6 1Q18 13 30 1" $_lid/>',
    MonsterEyes.stalks =>
      '<path d="M-39 1Q-27 13-15 1M15 1Q27 13 39 1" $_lid/>',
    MonsterEyes.single => '<path d="M-18 2Q0 19 18 2" $_lid/>',
    MonsterEyes.visor =>
      '<rect x="-37" y="-14" width="74" height="27" rx="13" '
          'fill="$inkColour"/><path d="M-23 0H-9M9 0H23" fill="none" '
          'stroke="#7BE3C6" stroke-width="4" stroke-linecap="round"/>',
  },
);

// a small open mouth, and a bubble that grows with every breath
String snoring({required bool isLive}) {
  final breath = isLive ? loop('scale', '.25;1;.25', 3.4) : '';
  return '${egg(0, 5, 7, 6, inkColour)}${egg(0, 8.5, 4, 2, pinkColour)}'
      '<g transform="translate(9 -5)"><g>$breath'
      '${dot(11, -7, 13, _bubble)}'
      '<circle cx="11" cy="-7" r="13" fill="none" stroke="$whiteColour" '
      'stroke-width="2.4"/>${line('M5-13q2-3 6-3', whiteColour, 3)}</g></g>';
}

final breathing = loop('scale', '1 1;1.012 1.03;1 1', 3.4);

final nightBack =
    dot(46, 42, 17, _moon) +
    dot(53, 37, 15, nightColour) +
    [
      for (final (x, y, r) in [(156, 48, 2.4), (22, 74, 1.8), (174, 74, 2.2)])
        dot(x, y, r, _moon),
    ].join() +
    outlined(
      soft('M24 96Q100 78 176 96 184 132 178 176H22Q16 132 24 96z', _linen, 16),
    );

// up to the chin, the hands stay warm
String drawBlanket(MonsterFrame frame) {
  final y = frame.kind.shoulderY - 4;
  final edge = 'M-20 ${n(y + 14)}Q100 ${n(y - 10)} 220 ${n(y + 14)}';
  return outlined(
    '${fill('${edge}V240H-20z', '{5}')}${line(edge, _linen, 17)}',
  );
}

final snores = [
  for (final (i, size) in [20, 26].indexed)
    '<g opacity="0"><animate attributeName="opacity" values="0;1;1;0" '
        'dur="4.2s" begin="-${n(round1(i * 2.1))}s" '
        'repeatCount="indefinite"/><g>'
        '${loop('translate', '132 78;146 62;140 44;156 22', 4.2, round1(i * 2.1))}'
        '${words('z', 0, 0, size, _linen)}</g></g>',
].join();
