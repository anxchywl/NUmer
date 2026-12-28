import 'dart:math';

import 'data/monster_chances.dart';
import 'data/monster_faces.dart';
import 'data/monster_hats.dart';
import 'data/monster_items.dart';
import 'data/monster_kind.dart';
import 'data/monster_kinds_1.dart';
import 'data/monster_kinds_2.dart';
import 'data/monster_kinds_3.dart';
import 'data/monster_kinds_food.dart';
import 'data/monster_kinds_things.dart';
import 'data/monster_kinds_winter.dart';
import 'data/monster_legends.dart';
import 'data/monster_signs.dart';
import 'data/monster_rewards.dart';
import 'data/monster_subcultures.dart';
import 'data/monster_types.dart';
import 'monster_night.dart';
import 'monster_place.dart';

const _kinds = [
  ...[...monsterKinds1, ...monsterKinds2, ...monsterKinds3],
  ...[...foodKinds, ...thingKinds, ...winterKinds],
];

// colour, kind, eyes, mouth, hat, clothes, item, pose, marks, tilt, theme.
// saved avatars depend on these numbers, a change redraws all of them
const _sizes = [10, 96, 12, 14, 100, 10, 100, 4, 5, 4, 100];
final int monsterCount = _sizes.reduce((a, b) => a * b);

const _nothing = 19;
const _signItem = 9;
const _santaHat = 17;
const _showerCap = 18;

// hair and a painted face need an ordinary head
final _legendKinds = [
  for (final kind in _kinds)
    if (kind.head == MonsterHead.hat &&
        kind.eyes == MonsterEyes.pair &&
        kind.lips == MonsterLips.mouth &&
        kind.eyeScale > .85 &&
        !kind.isBusy &&
        !kind.isPlain)
      kind,
];

// who a number draws, the same on every phone
class MonsterTraits {
  MonsterTraits(this.number)
    : assert(number >= 0 && number < monsterCount + monsterRewards.length),
      reward = _rewardOf(number),
      seed = (_rewardOf(number)?.look ?? number) % 9973 {
    var rest = reward?.look ?? number;
    final parts = [
      for (final size in _sizes)
        () {
          final part = rest % size;
          rest ~/= size;
          return part;
        }(),
    ];
    final theme = reward == null ? pickBy(themeChances, parts[10]) : '';
    colour = parts[0];
    eyes = parts[2];
    mouth = parts[3];
    pose = parts[7];
    tilt = theme == 'desk' ? 0 : parts[9];
    legend = switch (theme) {
      'legend' => monsterLegends[seed ~/ 8 % monsterLegends.length],
      'subculture' => monsterSubcultures[seed ~/ 8 % monsterSubcultures.length],
      _ => null,
    };
    // four in five have a type
    final typeRoll = seed ~/ 8 % 28;
    type = legend == null && reward == null && typeRoll < monsterTypes.length
        ? monsterTypes[typeRoll]
        : null;
    kind = reward != null
        ? reward!.kind
        : legend == null
        ? _kinds[parts[1]]
        : _legendKinds[parts[1] % _legendKinds.length];
    place = _placeOf(theme);
    final rolled = [
      _pick(type?.items, itemChances, parts[6]),
      _pick(type?.clothes, null, parts[5]),
      _pick(type?.hats, hatChances, parts[4]),
    ];
    final [someItem, someClothes, someHat] = _few(
      rolled,
      holdsSign: theme == 'sign',
    );
    hat = switch (place) {
      _ when reward != null => _nothing,
      MonsterPlace.snow => _santaHat,
      MonsterPlace.shower => _showerCap,
      _ => someHat,
    };
    clothes = reward == null ? legend?.clothes ?? someClothes : 0;
    item = switch (theme) {
      _ when reward != null => _nothing,
      // a placard takes both hands
      'police' || 'asleep' || 'desk' => _nothing,
      'sign' => _signItem,
      'winter' => winterItems[parts[6] % winterItems.length],
      'shower' => showerItems[parts[6] % showerItems.length],
      _ => legend?.item ?? someItem,
    };
    isBare = legend == null && hat == _nothing && clothes == 0 && held == null;
    // stripes and dots only where there is nothing else
    marks = isBare || !const [2, 3].contains(parts[8]) ? parts[8] : 0;
  }

  // a thing or two on a simple figure, one on a busy one, none in a scene
  List<int> _few(List<int> rolled, {required bool holdsSign}) {
    final isBusy = kind.isBusy || kind.isPlain;
    var room = place != MonsterPlace.none || holdsSign && isBusy
        ? 0
        : isBusy || holdsSign
        ? 1
        : 2;
    const empty = [_nothing, 0, _nothing];
    final kept = [...empty];
    for (var i = 0; i < 3 && room > 0; i++) {
      final slot = (i + number ~/ 11) % 3;
      if (rolled[slot] == empty[slot]) continue;
      if (slot == 0 && holdsSign) continue;
      if (slot == 2 && kind.head != MonsterHead.hat) continue;
      kept[slot] = rolled[slot];
      room--;
    }
    return kept;
  }

  final int number;

  // the numbers after all the generated ones
  final MonsterReward? reward;
  final int seed;
  late final MonsterType? type;
  late final MonsterLegend? legend;
  late final MonsterKind kind;
  late final int colour;
  late final int eyes;
  late final int mouth;
  late final int hat;
  late final int clothes;
  late final int item;
  late final MonsterPlace place;
  late final int pose;
  late final int marks;

  // no hat, no clothes and empty hands
  late final bool isBare;
  late final int tilt;

  static MonsterReward? _rewardOf(int number) =>
      number < monsterCount ? null : monsterRewards[number - monsterCount];

  static int _pick(List<int>? choices, Map<int, int>? chances, int part) {
    if (choices != null) return choices[part % choices.length];
    return chances == null ? part : pickBy(chances, part);
  }

  MonsterPlace _placeOf(String theme) => switch (theme) {
    'police' => MonsterPlace.police,
    'winter' => MonsterPlace.snow,
    'shower' => MonsterPlace.shower,
    'asleep' => MonsterPlace.night,
    'desk' => MonsterPlace.desk,
    'mood' => isTired ? MonsterPlace.rain : MonsterPlace.confetti,
    'papers' when isTired => MonsterPlace.papers,
    _ => MonsterPlace.none,
  };

  // three in ten have not slept for days, the others are happy
  bool get isTired => const [1, 3, 6].contains(seed % 10);

  MonsterLook get look {
    if (place == MonsterPlace.night) return sleepingLook(kind.eyes);
    final special = isTired ? tiredLooksOf : happyLooksOf;
    final looks = isTired ? tiredLooks : happyLooks;
    return special[kind.eyes] ?? looks[eyes % looks.length];
  }

  String get mouthBody {
    final mouths = isTired ? tiredMouths : happyMouths;
    return mouths[mouth % (mouths.length - (isBare ? 0 : 1))];
  }

  MonsterItem? get held => monsterItems[item];

  // a book or a laptop takes both hands
  bool get hasBook => item == 8 || item == 14;
  bool get hasLaptop => item == 14;

  MonsterHat? get worn =>
      legend?.hair ??
      switch (kind.head) {
        MonsterHead.hat when place == MonsterPlace.night => nightcap,
        MonsterHead.hat => hat < monsterHats.length ? monsterHats[hat] : null,
        MonsterHead.raised => hat > 11 && hat < 17 ? monsterHats[8] : null,
        _ => null,
      };

  String get sign {
    final signs = monsterSignsOf[type?.id] ?? monsterSigns;
    return signs[seed ~/ 3 % signs.length];
  }

  // a steady value between two limits that belongs to this monster
  double between(double low, double high, int salt) {
    final value = low + (high - low) * (seed * salt % 101) / 100;
    return (value * 10 + 0.5).floor() / 10;
  }
}

// somebody of another colour, kind and type than the one before
int nextMonster(int? before, Random random) {
  final old = before == null ? null : MonsterTraits(before);
  while (true) {
    var number = 0;
    for (final size in _sizes.reversed) {
      number = number * size + random.nextInt(size);
    }
    final next = MonsterTraits(number);
    if (old == null ||
        next.colour != old.colour &&
            next.kind != old.kind &&
            (next.type == null || next.type != old.type)) {
      return next.number;
    }
  }
}
