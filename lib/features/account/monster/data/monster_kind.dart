enum MonsterEyes { pair, single, stalks, visor }

enum MonsterLips { mouth, beak, trunk, tentacles, tusks }

// what the top of the head leaves room for
enum MonsterHead { hat, bare, raised, stalk, mushroom, eggshell, helmet }

// every body is svg markup, {0} to {8} are the colours of the palette
class MonsterKind {
  const MonsterKind({
    required this.top,
    required this.profile,
    required this.faceY,
    required this.neckY,
    required this.shoulderY,
    required this.peak,
    this.mouthY,
    this.mouthScale = 1,
    this.eyeScale = 1,
    this.hasFixedPeak = false,
    this.brimLimit,
    this.hasCrest = false,
    this.eyes = MonsterEyes.pair,
    this.lips = MonsterLips.mouth,
    this.head = MonsterHead.hat,
    this.hasFlower = false,
    this.hasNose = false,
    this.isPlain = false,
    this.isBusy = false,
    this.hasMarks = false,
    this.hasBigEars = false,
    this.tones,
    this.back = '',
    this.backUnderHat,
    this.front = '',
    this.chestPrint = '',
    this.over = '',
    this.crown = '',
  });

  final double top;

  // half widths and heights down one side
  final String profile;
  final double faceY;
  final double neckY;
  final double shoulderY;

  // the highest point, ears and horns included
  final double peak;
  final double? mouthY;
  final double mouthScale;
  final double eyeScale;
  final bool hasFixedPeak;
  final double? brimLimit;
  final bool hasCrest;
  final MonsterEyes eyes;
  final MonsterLips lips;
  final MonsterHead head;
  final bool hasFlower;
  final bool hasNose;
  final bool isPlain;

  // wings, a mane or a shell are enough to look at
  final bool isBusy;
  final bool hasMarks;

  // big enough to stand out from under a wig
  final bool hasBigEars;

  // skin, shade, belly and dark, when it cannot be any colour
  final String? tones;
  final String back;
  final String? backUnderHat;
  final String front;
  final String chestPrint;
  final String over;
  final String crown;
}

class MonsterHat {
  const MonsterHat({
    required this.height,
    required this.dip,
    required this.body,
    this.brim,
    this.edge = 0,
    this.corner,
    this.badge = '',
    this.badgeX = 0,
    this.fall = 0,
    this.isPerched = false,
    this.isSmall = false,
  });

  final double height;

  // how far the brim stays above the eyes
  final double dip;
  final String body;

  // round details stay round when the brim stretches
  final String badge;
  final double badgeX;

  // half the width it has to cover, without one the head stays whole
  final double? brim;

  // how far under the brim line the head may stop
  final double edge;

  // wide corners can hit the circle before the top does
  final (double, double)? corner;

  // how far long hair hangs under the brim line, it is as wide as the face there
  final double fall;
  final bool isPerched;
  final bool isSmall;
}

// a look everybody recognises, drawn round the face of any animal
class MonsterLegend {
  const MonsterLegend({
    required this.id,
    required this.hair,
    required this.cloth,
    this.clothes = 0,
    this.item,
    this.tones,
    this.back = '',
    this.paint = '',
    this.underLip = '',
    this.lip = '',
    this.over = '',
    this.neck = '',
    this.hasNecklace = false,
  });

  final String id;
  final MonsterHat hair;

  // hair behind the head
  final String back;
  final String cloth;
  final int clothes;
  final int? item;
  final String? tones;

  // under the eyes, under the mouth, over the mouth and over the eyes
  final String paint;
  final String underLip;
  final String lip;
  final String over;
  final String neck;

  // the neck goes round the body and ends behind it
  final bool hasNecklace;
}

// round a handle, round a cup from its side, or under something flat
enum MonsterGrip { fist, cup, palm }

class MonsterItem {
  const MonsterItem({
    required this.half,
    required this.tilt,
    required this.body,
    this.offset = 0,
    this.grip = MonsterGrip.fist,
    this.lift = 0,
    this.isSign = false,
    this.hasWords = false,
    this.isBitten = false,
  });

  // how far the fingers reach round it
  final double half;
  final double tilt;
  final double offset;
  final String body;
  final MonsterGrip grip;

  // how much higher than usual the hand holds it
  final double lift;
  final bool isSign;
  final bool hasWords;
  final bool isBitten;
}

class MonsterLook {
  const MonsterLook({
    required this.body,
    this.lenses = '',
    this.isStill = false,
  });

  final String body;

  // x, y and radius of each eye, for glasses to sit on
  final String lenses;

  // eyes that are already closed do not blink
  final bool isStill;
}

class MonsterType {
  const MonsterType({
    required this.id,
    required this.hats,
    required this.clothes,
    required this.items,
  });

  final String id;
  final List<int> hats;
  final List<int> clothes;
  final List<int> items;
}
