import 'monster_arms.dart';
import 'monster_frame.dart';
import 'monster_hand.dart';
import 'monster_markup.dart';

String drawBook(MonsterFrame frame, MonsterArms arms) {
  final reach = mirrored(
    (side) => arms.limb(
      side,
      '${arms.curve(side, const [(20, 18), (12, 38)])} ${100 + side * 34} 180',
    ),
  );
  final hands = mirrored(
    (side) => place(
      100 + side * 32,
      175,
      drawSideHand(frame.traits.gripOf(side)),
      side: side,
    ),
  );
  final thing = frame.traits.hasLaptop
      ? _laptop(frame.traits.seed.isOdd ? '#F0C95A' : pinkColour)
      : _pages(frame.isDressed ? '{6}' : '{5}');
  return '$reach<g class="k">${outlined(thing)}$hands</g>';
}

String _laptop(String sticker) =>
    soft(
      'M68 152H132Q136 152 136 156V192H64V156Q64 152 68 152z',
      '#8D95A6',
      4,
    ) +
    fill('M118 150H132Q138 151 138 156V194H124z', '#747C8E') +
    dot(100, 170, 7, sticker) +
    line('M84 155l7 5M84 161l6-7', '#F6F1E4', 2.6) +
    pill(60, 189, 80, 9, '#A9B1C1', 4);

String _pages(String cover) =>
    soft(
      'M100 157Q82 148 66 153V190Q84 186 100 194 116 186 134 190V153'
          'Q118 148 100 157z',
      '{8}',
      6,
    ) +
    fill('M100 160Q84 151 69 156V187Q85 184 100 191z', cover) +
    fill('M100 160Q116 151 131 156V187Q115 184 100 191z', cover) +
    line('M100 159V191', '{8}', 3) +
    line('M108 162l10-1.6M108 168l5-.8', '{8}', 3);
