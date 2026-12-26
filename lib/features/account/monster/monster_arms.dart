import 'monster_book.dart';
import 'monster_carry.dart';
import 'monster_desk.dart';
import 'monster_frame.dart';
import 'monster_hand.dart';
import 'monster_markup.dart';
import 'monster_night.dart';
import 'monster_place.dart';

const _thickness = 16;

// how the mouth joins in
enum MonsterAct { sip, suck, lick, chew, gasp, yawn }

typedef MonsterFront = ({String body, MonsterAct? act});

MonsterFront drawFront(MonsterFrame frame) {
  final arms = MonsterArms(frame);
  final item = frame.item;
  if (frame.traits.place == MonsterPlace.police) {
    return drawPlacard(frame, arms);
  }
  if (frame.traits.place == MonsterPlace.desk) return drawDesk(frame, arms);
  if (frame.traits.place == MonsterPlace.night) {
    return (body: drawBlanket(frame), act: null);
  }
  if (item != null) return drawCarry(frame, arms, item);
  if (frame.traits.hasBook) return (body: drawBook(frame, arms), act: null);
  final body = switch (frame.traits.pose) {
    0 => arms.hanging(-1) + arms.waving(1),
    1 => arms.onHip(-1) + arms.hanging(1),
    2 => arms.onHip(-1) + arms.onHip(1),
    _ => arms.hanging(-1) + arms.hanging(1),
  };
  return (body: body, act: null);
}

// an arm is one soft line, the elbow falls to the side, never to the front
class MonsterArms {
  MonsterArms(this._frame);

  final MonsterFrame _frame;

  bool get _hasSleeve => _frame.isDressed;
  bool get _hasHood => _frame.hasHood && _hasSleeve;
  double get _y => _frame.shoulderY;
  double get _x => _frame.shoulder;
  String get _skin => _hasHood ? '{5}' : '{0}';

  String _tube(String d, String colour, num width, [String motion = '']) =>
      '<path d="$d" fill="none" stroke="$colour" '
      'stroke-width="${n(width)}" stroke-linecap="round">$motion</path>';

  String _arm(String d, [String motion = '']) {
    final arm = _tube(d, _skin, _thickness, motion);
    if (!_hasSleeve || _hasHood) return arm;
    String sleeve(String colour, int width, int length) =>
        '<path d="$d" pathLength="100" stroke-dasharray="$length 200" '
        'fill="none" stroke="$colour" stroke-width="$width">$motion</path>';
    return arm + sleeve(inkColour, 22, 46) + sleeve('{5}', 19, 42);
  }

  // hides the seam where the arm leaves the body
  String _joint(int side) => _hasSleeve && !_hasHood
      ? dot(100 + side * (_x - 2), _y, 10, '{5}')
      : dot(100 + side * (_x - 3.5), _y - 1, 9, _skin);

  String limb(int side, String d, [String motion = '']) {
    final arm = _arm(d, motion);
    return ink(arm) + arm + _joint(side);
  }

  // from the shoulder, each pair away from it
  String curve(int side, List<(num, num)> points) {
    String at((num, num) p) =>
        '${r1(100 + side * (_x + p.$1))} ${n(_y + p.$2)}';
    return 'M${r1(100 + side * _x)} ${n(_y)}C${points.map(at).join(' ')}';
  }

  String hanging(int side) => limb(
    side,
    '${curve(side, const [(13, 14), (13, 34)])} '
    '${r1(100 + side * (_x + 9))} 212',
  );

  String onHip(int side) =>
      limb(side, curve(side, const [(34, 16), (26, 34), (-3, 42)]));

  String waving(int side) {
    final x = 100 + side * (_x + 19), y = _y + 17;
    final handX = 100 + side * (_x + 25), handY = _y - 14;
    final upper = _arm(
      '${curve(side, const [(8, 14), (14, 20)])} ${r1(x)} ${r1(y)}',
    );
    final lower = moving(
      'v',
      x,
      y,
      _tube('M${r1(x)} ${r1(y)}L${r1(handX)} ${r1(handY)}', _skin, _thickness) +
          place(handX + side * 2, handY - 4, openPalm, side: side, turn: 8),
    );
    return ink(upper) + ink(lower) + upper + lower + _joint(side);
  }
}
