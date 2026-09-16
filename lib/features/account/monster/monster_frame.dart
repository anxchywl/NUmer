import 'dart:math' as math;

import 'data/monster_kind.dart';
import 'monster_clock.dart';
import 'monster_markup.dart';
import 'monster_outline.dart';
import 'monster_traits.dart';

const _scarfDepth = 23.0;
const _necklaceDepth = 15.0;
const _necklaceRise = 6.0;

// the measures every part of one monster is cut to
class MonsterFrame {
  MonsterFrame(this.traits, {required this.isLive})
    : outline = MonsterOutline(traits.kind),
      look = traits.look,
      hat = traits.worn,
      item = traits.held,
      clock = MonsterClock(
        period: traits.held == null
            ? traits.between(9, 14, 71)
            : traits.between(8, 12, 71),
        phase: traits.between(0, 8, 61),
      ),
      peak = traits.kind.peak;

  final MonsterTraits traits;
  final bool isLive;
  final MonsterOutline outline;
  final MonsterLook look;
  final MonsterHat? hat;
  final MonsterItem? item;
  final MonsterClock clock;

  // the highest point so far, clothes and hats can raise it
  double peak;

  // the body, a hat hides what is above its brim
  late String body = outline.path;

  MonsterKind get kind => traits.kind;
  late final double eyeScale = kind.eyeScale * .97;
  late final double mouthY = kind.mouthY ?? kind.faceY + 24;

  // under a drawn nose the mouth sits lower
  late final double lipY = mouthY + (kind.hasNose ? 4 : 0);
  late final double mouthSize = kind.mouthScale * eyeScale;

  bool get hasHelmet => kind.head == MonsterHead.helmet;
  bool get hasHood => traits.clothes == 7;
  bool get isDressed =>
      !hasHelmet && (traits.clothes == 7 || traits.clothes == 8);

  // a trunk or tentacles hang where a collar would be
  bool get hidesNeck =>
      kind.lips == MonsterLips.trunk || kind.lips == MonsterLips.tentacles;
  bool get canChew => kind.lips == MonsterLips.mouth;

  // x, y and radius of each eye
  late final List<List<double>> lenses = [
    if (look.lenses.isNotEmpty)
      for (final (i, _) in _lensNumbers.indexed)
        if (i % 3 == 0) _lensNumbers.sublist(i, i + 3),
  ];
  late final List<double> _lensNumbers = look.lenses
      .split(' ')
      .map(double.parse)
      .toList();

  late final double neckWidth = outline.widthAt(kind.neckY);

  bool get hasScarf => traits.clothes == 1 && !hasHelmet && !hidesNeck;

  // a chain, a tie or beads go round the neck and end behind it
  late final bool hasNecklace =
      !hasHelmet &&
      (const [2, 3, 9].contains(traits.clothes) && !hidesNeck ||
          (traits.legend?.hasNecklace ?? false));
  late final double necklaceY = kind.neckY - _necklaceRise;
  late final double necklaceWidth = outline.widthAt(necklaceY);

  // the arms leave the body below what is worn round the neck, not out of it
  late final double shoulderY = math.max(
    kind.shoulderY,
    hasScarf
        ? kind.neckY + _scarfDepth
        : hasNecklace
        ? kind.neckY + _necklaceDepth
        : 0,
  );
  late final double shoulder = outline.widthAt(shoulderY) - 8;

  // round the neck, its ends are cut where the body ends
  String necklace(num hang) =>
      'M${r1(98 - necklaceWidth)} ${r1(necklaceY)}'
      'Q100 ${r1(necklaceY + hang)} '
      '${r1(102 + necklaceWidth)} ${r1(necklaceY)}';

  // across the neck, wider by the first and hanging by the second
  String neckline(num wider, num hang) =>
      'M${r1(100 - neckWidth - wider)} ${r1(kind.neckY)}'
      'Q100 ${r1(kind.neckY + hang)} '
      '${r1(100 + neckWidth + wider)} ${r1(kind.neckY)}';
}
