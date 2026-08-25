import 'dart:math';
import 'dart:ui';

// drawn at this width, a narrower screen gets smaller circles
const _boardWidth = 354.0;
const _podiumHeight = 280.0;
const _captionTop = [182.0, 212.0, 212.0];
const _radii = [50.0, 40.0, 40.0];
const _sideways = [0.0, -117.0, 117.0];
const _captionGap = 14.0;
const _maximumSpread = 1.15;

const podiumPlaces = 3;
const rowAvatarX = 66.0;
const rowGap = 14.0;
const captionWidth = 120.0;

// the ring around a circle on the podium, a gap and the metal
const ringWidth = 6.0;

// from the middle of a circle to its edge at the lower right
const _lean = 0.7071;

// where a member stands, between the podium and a row while moving
class Spot {
  const Spot({
    required this.center,
    required this.radius,
    required this.podium,
    required this.box,
    required this.finger,
  });

  final Offset center;
  final double radius;

  // 1 on the podium and 0 in a row
  final double podium;

  // what a tap can hit
  final Rect box;
  final Offset finger;

  double get ring => radius + ringWidth * podium;

  static Spot lerp(Spot a, Spot b, double t) => Spot(
    center: Offset.lerp(a.center, b.center, t)!,
    radius: lerpDouble(a.radius, b.radius, t)!,
    podium: lerpDouble(a.podium, b.podium, t)!.clamp(0, 1),
    box: Rect.lerp(a.box, b.box, t)!,
    finger: Offset.lerp(a.finger, b.finger, t)!,
  );
}

class SpotLayout {
  SpotLayout({required this.width, required this.textScale})
    : _size = min(1, width / _boardWidth),
      isStacked = width / textScale < 320;

  final double width;
  final double textScale;
  final double _size;

  // the time goes under the name where both do not fit one line
  final bool isStacked;

  double get rowHeight => max(64, (isStacked ? 38 : 20) * textScale + 24);

  double get captionRoom => captionWidth * _size;

  // two lines of a name and the time
  double get _captionHeight => 58 * textScale;

  double get podiumHeight =>
      max(_podiumHeight, _captionTop.last + _captionHeight + 10);

  // the cup stands over the first place
  Offset get cup => Offset(width / 2, _first.center.dy - _first.ring - 26);

  late final Spot _first = spot(0);

  double heightFor(int members) {
    // nobody stands lower beside a single member
    if (members == 1) return _captionTop.first + _captionHeight + 10;
    final rows = max(0, members - podiumPlaces);
    return podiumHeight + rows * (rowHeight + rowGap) - (rows > 0 ? rowGap : 0);
  }

  Spot spot(int index) => index < podiumPlaces ? _onPodium(index) : _row(index);

  Spot _onPodium(int index) {
    final radius = _radii[index] * _size;
    final ring = radius + ringWidth;
    final spread = min(_maximumSpread, width / _boardWidth);
    final center = Offset(
      width / 2 + _sideways[index] * spread,
      _captionTop[index] - _captionGap - ring,
    );
    final finger = center + Offset(ring, ring) * _lean;
    final half = max(captionRoom / 2, ring * _lean + 24);
    final left = center.dx - half;
    return Spot(
      center: center,
      radius: radius,
      podium: 1,
      finger: finger,
      box: Rect.fromLTRB(
        // the first place is on top and leaves the finger beside it alone
        index == 0 ? max(left, _onPodium(1).finger.dx + 24) : left,
        center.dy - ring,
        center.dx + half,
        _captionTop[index] + _captionHeight,
      ),
    );
  }

  Spot _row(int index) {
    final top = podiumHeight + (index - podiumPlaces) * (rowHeight + rowGap);
    final middle = top + rowHeight / 2;
    return Spot(
      center: Offset(rowAvatarX, middle),
      radius: 22,
      podium: 0,
      finger: Offset(width - 27, middle),
      box: Rect.fromLTWH(0, top, width, rowHeight),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SpotLayout &&
      other.width == width &&
      other.textScale == textScale;

  @override
  int get hashCode => Object.hash(width, textScale);
}
