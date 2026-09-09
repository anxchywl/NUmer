import 'monster_arms.dart';
import 'monster_clock.dart';
import 'monster_frame.dart';
import 'monster_hand.dart';
import 'monster_markup.dart';

const _wood = '#C98A4B';
const _woodShade = '#9A6230';
const _paper = '#F6F1E4';
const _paperInk = '#B9B4A6';
const _lamp = '#D2503F';
const _thoughts = ['x=?', '2+2', 'why', 'F=ma', '???', '3 am', 'n+1', 'due'];

final readingGaze = loop('translate', '-3 4;3 4;-3 4', 2.6);

String drawThoughts(MonsterFrame frame) => [
  for (final (i, (x, y)) in [(156, 44), (44, 44)].indexed)
    '<g opacity="0"><animate attributeName="opacity" values="0;1;1;0;0;0" '
        'dur="6s" begin="-${i * 3}s" repeatCount="indefinite"/>'
        '<g>${loop('translate', '$x ${y + 8};$x $y;$x ${y - 6}', 6, i * 3)}'
        '${outlined(pill(-17, -10, 34, 20, _paper, 8))}'
        '${words(_thoughts[(frame.traits.seed ~/ 5 + i * 3) % _thoughts.length], 0, 0, 12, inkColour, room: 26)}'
        '</g></g>',
].join();

// the desk belongs to the figure, so the hands can lie on it
MonsterFront drawDesk(MonsterFrame frame, MonsterArms arms) {
  final reach = mirrored(
    (side) => arms.limb(
      side,
      '${arms.curve(side, const [(16, 12), (14, 26)])} ${100 + side * 30} 178',
    ),
  );
  final still = place(
    71,
    180,
    drawSideHand(frame.traits.gripOf(-1) == 3 ? 0 : 2),
    side: -1,
  );
  final writes = frame.isLive
      ? loop('translate', '0 0;-3 1;1 0;-2 2;4 1;0 0', 1.3)
      : '';
  final pencil = place(
    -6,
    2,
    pill(-3, -30, 6, 34, '#EDB83A', 1) +
        fill('M-3 4H3L0 12z', '#FFE3BC') +
        pill(-3, -34, 6, 6, pinkColour, 2),
    turn: 24,
  );
  final writing =
      '<g transform="translate(127 177)"><g>$writes'
      '${outlined(pencil)}${drawSideHand(0)}</g></g>';
  final body =
      outlined(_books) +
      outlined(_lampBody) +
      outlined(_top) +
      _sheet +
      reach +
      still +
      writing;
  return (body: body, act: null);
}

final _top =
    fill('M-60 168H260V260H-60z', _wood) +
    fill('M-60 192H260V260H-60z', _woodShade);

final _sheet =
    outlined(fill('M78 171H122L130 190H70z', _paper)) +
    line('M84 176H108M82 181H112M80 186H98', _paperInk, 2);

final _books = [
  for (final (i, (x, width, colour)) in [
    (26, 34, '#5B8DEF'),
    (30, 30, '#5E9A52'),
    (27, 33, '#EDB83A'),
  ].indexed)
    pill(x, 158 - i * 11, width, 11, colour, 2) +
        pill(x + 4, 160.5 - i * 11, 4, 6, _paper, 1),
].join();

final _lampBody =
    line('M158 166L178 142 172 118', '#6B7286', 5) +
    pill(146, 162, 26, 8, '#6B7286', 3) +
    soft('M160 132L174 108Q188 108 188 122L180 142z', _lamp, 4);
