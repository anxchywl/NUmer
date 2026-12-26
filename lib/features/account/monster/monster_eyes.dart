import 'data/monster_kind.dart';
import 'monster_frame.dart';
import 'monster_markup.dart';
import 'monster_scene_events.dart';

final _paint = RegExp('(fill|stroke)="(?!none|rgba)[^"]*"');

String drawEyes(MonsterFrame frame, MonsterEvent event, String gaze) {
  final hasShades = frame.traits.clothes == 6;
  final glasses = hasShades
      ? _shades(frame)
      : frame.traits.clothes == 4
      ? _glasses(frame)
      : '';
  final eyes = hasShades ? '' : _open(frame, event, gaze);
  return place(100, frame.kind.faceY, eyes + glasses, scale: frame.eyeScale);
}

String _open(MonsterFrame frame, MonsterEvent event, String gaze) {
  var body = frame.look.body;
  if (gaze.isNotEmpty) body = body.replaceAll('<g class="q">', '<g>$gaze');
  final blinking = frame.look.isStill ? body : '<g class="e">$body</g>';
  final eyes = '<g>${event.squint}$blinking</g>';
  if (!event.closesEyes) return eyes;
  final closed = frame.clock.transform(
    'scale',
    const [0, .56, .565, .7, .705, 1],
    const ['1 0', '1 0', '1 .07', '1 .07', '1 0', '1 0'],
  );
  final dark = body.replaceAllMapped(_paint, (m) => '${m[1]}="$inkColour"');
  return '$eyes<g transform="scale(1 0)">$closed$dark</g>';
}

String _glasses(MonsterFrame frame) {
  if (frame.lenses.isEmpty) return '';
  final [x, y, r] = frame.lenses.first;
  final [lastX, lastY, lastR] = frame.lenses.last;
  final half = _temple(frame);
  final rims = [
    for (final [x, y, r] in frame.lenses)
      '<circle cx="${n(x)}" cy="${n(y)}" r="${n(r + 4)}" fill="#D9F1FF" fill-opacity=".15" '
          'stroke="$inkColour" stroke-width="3.6"/>',
  ].join();
  final bridge = frame.lenses.length < 2
      ? ''
      : line(
          'M${n(x + r + 4)} ${n(y - 1)}'
          'L${n(lastX - lastR - 4)} ${n(lastY - 1)}',
          inkColour,
          4,
        );
  final sides = half <= lastX + lastR + 4
      ? ''
      : line(
          'M${n(x - r - 4)} -2L${r1(-half + 2)} -5'
          'M${n(lastX + lastR + 4)} ${n(lastY - 2)}L${r1(half - 2)} -5',
          inkColour,
          4,
        );
  return rims + bridge + sides;
}

double _temple(MonsterFrame frame) => switch (frame.kind.eyes) {
  MonsterEyes.single => 30,
  MonsterEyes.stalks => 48,
  _ => frame.outline.widthAt(frame.kind.faceY) / frame.eyeScale,
};

String _shades(MonsterFrame frame) {
  final half = _temple(frame);
  final single = frame.kind.eyes == MonsterEyes.single;
  final width = single ? 22.0 : 15.0;
  final side = frame.kind.eyes == MonsterEyes.stalks ? 27.0 : 18.0;
  final lens =
      soft('M-14-9H15C17 4 10 13 0 13S-14 6-14-9z', inkColour, 4) +
      line('M-6-5l-5 9', '#8D98AA', 3.5);
  return line('M${r1(-half + 2)} -6H${r1(half - 2)}', inkColour, 5) +
      (single
          ? place(0, 0, lens, scale: width / 15)
          : mirrored((direction) => place(direction * side, 0, lens)));
}
