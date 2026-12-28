import 'monster_kind.dart';

// a character that only a long streak gives, never a generated one
class MonsterReward {
  const MonsterReward({
    required this.id,
    required this.from,
    required this.look,
    required this.kind,
  });

  final String id;

  // the length of the streak in days
  final int from;

  // the number whose backdrop, eyes, mouth and pose it takes
  final int look;
  final MonsterKind kind;
}

// saved avatars depend on this order, new ones go to the end
const monsterRewards = [
  MonsterReward(id: 'comet', from: 7, look: 338688806400, kind: _comet),
  MonsterReward(id: 'planet', from: 30, look: 32262487687, kind: _planet),
  MonsterReward(id: 'galaxy', from: 100, look: 645123402243, kind: _galaxy),
  MonsterReward(id: 'sun', from: 365, look: 48385337289, kind: _sun),
];

const _comet = MonsterKind(
  top: 50,
  profile: '26 54 46 82 50 118 52 170 51 230',
  faceY: 92,
  neckY: 133,
  shoulderY: 145,
  peak: 24,
  head: MonsterHead.bare,
  tones: '6CBFE0 4394BA DDF3FA 1D4D68',
  back:
      '<path d="M50 98C44 58 66 34 100 32C118 31 134 30 148 22C146 34 142 41 137 46C148 47 157 46 166 42C162 56 155 63 146 68C154 72 162 73 171 72C164 88 154 98 142 102z" fill="#F4F9FC" stroke="#F4F9FC" stroke-width="4" stroke-linejoin="round"/>'
      '<path d="M116 42Q128 41 138 35M132 59Q144 60 153 56M138 84Q149 86 158 82" fill="none" stroke="#A9DBEE" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
  front:
      '<circle cx="66" cy="168" r="5" fill="#DDF3FA"/><circle cx="134" cy="156" r="4" fill="#DDF3FA"/><circle cx="128" cy="184" r="6" fill="#DDF3FA"/>',
  crown:
      '<path d="M-37 22C-38-8-14-22 12-20 26-19 36-23 46-31 45-16 38-6 27-2 34-1 39-2 45-5 38 10 22 12 8 8-8 4-24 10-37 22z" fill="#F4F9FC" stroke="#F4F9FC" stroke-width="4" stroke-linejoin="round"/>'
      '<path d="M-24 4Q-10-9 12-9" fill="none" stroke="#A9DBEE" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
);

const _planet = MonsterKind(
  top: 36,
  profile: '34 43 53 68 55 96 42 124 37 140 43 168 46 230',
  faceY: 97,
  neckY: 137,
  shoulderY: 150,
  peak: 26,
  head: MonsterHead.bare,
  tones: 'E58F6C BE6545 F8CFA8 6B2A17',
  back:
      '<g transform="translate(100 56) rotate(-13)"><path d="M-70 0A70 20 0 0 1 70 0A70 9 0 0 0-70 0z" fill="#B48FD6" stroke="#B48FD6" stroke-width="4" stroke-linejoin="round"/></g>',
  front:
      '<path d="M40 74Q100 92 162 62V80Q100 112 40 92z" fill="#EFA883"/><path d="M42 114Q100 134 160 104V116Q100 146 42 126z" fill="#EFA883"/>'
      '<circle cx="77" cy="50" r="6" fill="{1}"/><circle cx="118" cy="44" r="4" fill="{1}"/><circle cx="142" cy="96" r="5" fill="{1}"/><circle cx="72" cy="172" r="8" fill="{1}"/>',
  over:
      '<g transform="translate(100 56) rotate(-13)"><path d="M-70 0A70 22 0 0 0 70 0A70 9 0 0 1-70 0z" fill="#DDC2F2" stroke="#DDC2F2" stroke-width="4" stroke-linejoin="round"/></g>',
);

const _galaxy = MonsterKind(
  top: 48,
  profile: '27 52 47 80 50 118 53 170 52 230',
  faceY: 92,
  neckY: 134,
  shoulderY: 146,
  peak: 18,
  head: MonsterHead.bare,
  tones: '4A3D96 332871 7E6BD0 B9A9F2',
  front:
      '<path d="M100 176C96 168 110 162 116 171C123 183 108 196 93 190C74 182 76 156 98 151C124 146 142 162 140 186" fill="none" stroke="#B59AF0" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>'
      '<circle cx="66" cy="116" r="3.5" fill="#FFE9A6"/><circle cx="136" cy="112" r="3" fill="#F6B7D8"/><circle cx="70" cy="194" r="4" fill="#FFE9A6"/>',
  crown:
      '<path d="M-43 24C-58 16-54-5-38-6-42-24-20-34-7-25 2-42 34-38 34-18 52-20 58 6 43 24 36 8 20 4 10 10-4 2-30 4-43 24z" fill="#E58BC0" stroke="#E58BC0" stroke-width="4" stroke-linejoin="round"/>'
      '<path d="M4-9C2-16 14-19 18-11 22 0 6 5-6-1-20-8-14-25 2-27M-36 6Q-34-1-27-2M40 4Q36-7 27-7" fill="none" stroke="#FBD0E6" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
);

const _sun = MonsterKind(
  top: 38,
  profile: '33 45 52 70 53 98 43 124 41 142 47 170 49 230',
  faceY: 90,
  neckY: 137,
  shoulderY: 150,
  peak: 6,
  head: MonsterHead.bare,
  tones: 'FFC93C E59A1B FFE9A0 8A4A00',
  back: '$_shortRays$_longRays',
  front:
      '<path d="M66 60Q76 47 92 45" fill="none" stroke="#FFF0B8" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>'
      '<circle cx="62" cy="110" r="8" fill="#F59A4A"/><circle cx="138" cy="110" r="8" fill="#F59A4A"/>',
  over:
      '<g transform="translate(100 50)"><path d="M-30 5L-35-23-17-10 0-31 17-10 35-23 30 5Q0 15-30 5z" fill="#F0662E" stroke="#F0662E" stroke-width="5" stroke-linejoin="round"/>'
      '<circle cx="0" cy="-5" r="5" fill="#FFF0B8"/><circle cx="-18" cy="-1" r="3.5" fill="#FFC93C"/><circle cx="18" cy="-1" r="3.5" fill="#FFC93C"/></g>',
);

const _longRays =
    '<path d="M60 108L26 110L54 92zM54 80L26 62L60 64zM66 55L54 23L81 44zM91 41L100 8L109 41zM119 44L146 23L134 55zM140 64L174 62L146 80zM146 92L174 110L140 108z" fill="#F0872B" stroke="#F0872B" stroke-width="5" stroke-linejoin="round"/>';

const _shortRays =
    '<path d="M69 120L47 125L58 105zM55 95L34 86L55 77zM58 67L47 47L69 52zM78 46L80 23L94 40zM106 40L120 23L122 46zM131 52L153 47L142 67zM145 77L166 86L145 95zM142 105L153 125L131 120z" fill="#FFE08A" stroke="#FFE08A" stroke-width="5" stroke-linejoin="round"/>';
