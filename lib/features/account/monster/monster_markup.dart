const inkColour = '#1F1B2B';
const pinkColour = '#D9707A';
const goldColour = '#EDB83A';
const whiteColour = '#FFFFFF';
const _outline = 4.2;

// whole numbers without a point, as svg writes them
String n(num value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();

double round1(num value) => (value * 10 + 0.5).floor() / 10;

String r1(num value) => n(round1(value));

String line(String d, String colour, num width) =>
    '<path d="$d" fill="none" stroke="$colour" stroke-width="${n(width)}" '
    'stroke-linecap="round" stroke-linejoin="round"/>';

String fill(String d, String colour) => '<path d="$d" fill="$colour"/>';

String soft(String d, String colour, num width) =>
    '<path d="$d" fill="$colour" stroke="$colour" '
    'stroke-width="${n(width)}" stroke-linejoin="round"/>';

String dot(num x, num y, num r, String colour) =>
    '<circle cx="${r1(x)}" cy="${r1(y)}" r="${r1(r)}" fill="$colour"/>';

String egg(num x, num y, num rx, num ry, String colour, [num turn = 0]) {
  final transform = turn == 0
      ? ''
      : ' transform="rotate(${n(turn)} ${r1(x)} ${r1(y)})"';
  return '<ellipse cx="${r1(x)}" cy="${r1(y)}" rx="${r1(rx)}" '
      'ry="${r1(ry)}" fill="$colour"$transform/>';
}

String pill(num x, num y, num width, num height, String colour, num radius) =>
    '<rect x="${r1(x)}" y="${r1(y)}" width="${r1(width)}" '
    'height="${r1(height)}" rx="${r1(radius)}" fill="$colour"/>';

// a side of -1 mirrors it
String place(
  num x,
  num y,
  String body, {
  num scale = 1,
  num turn = 0,
  int? side,
}) {
  final rotate = turn == 0 ? '' : ' rotate(${r1(turn)})';
  final size = side != null
      ? ' scale($side 1)'
      : scale == 1
      ? ''
      : ' scale(${n(round1(scale * 100) / 100)})';
  return '<g transform="translate(${r1(x)} ${r1(y)})$rotate$size">$body</g>';
}

String mirrored(String Function(int side) draw) => draw(-1) + draw(1);

// moves on its own round the point, the name says how
String moving(String motion, num x, num y, String body) =>
    '<g class="$motion" style="transform-origin:${r1(x)}px ${r1(y)}px">'
    '$body</g>';

// with a `room` they shrink to it, and `y` is their middle
String words(String text, num x, num y, num size, String colour, {num? room}) {
  final limit = room == null ? '' : ' textLength="${n(room)}"';
  return '<text x="${n(x)}" y="${n(y)}" font-size="${n(size)}"$limit '
      'fill="$colour">$text</text>';
}

final _text = RegExp('<text.*?</text>');
final _shape = RegExp('<(path|rect|circle|ellipse)([^>]*?)(/?)>');
final _strokeWidth = RegExp(r' stroke-width="([\d.]+)"');
final _paint = RegExp(
  ' (fill|stroke|stroke-width|stroke-linecap|stroke-linejoin|fill-opacity)'
  '="[^"]*"',
);
final _unlined = RegExp(
  r'fill="rgba|fill-opacity|dasharray="[\d.]+ [\d.]{1,3}"',
);

// the same shapes, a little larger and dark
String ink(String body) => body.replaceAll(_text, '').replaceAllMapped(_shape, (
  match,
) {
  final attributes = match[2]!;
  final isLine = attributes.contains(' fill="none"');
  final width = double.parse(_strokeWidth.firstMatch(attributes)?[1] ?? '0');
  final skips =
      _unlined.hasMatch(attributes) || isLine && width < _outline + 0.4;
  final own = attributes.replaceAll(_paint, '');
  if (skips) return '<${match[1]}$own fill="none"${match[3]}>';
  return '<${match[1]}$own fill="${isLine ? 'none' : inkColour}" '
      'stroke="$inkColour" stroke-width="${r1(width + _outline)}" '
      'stroke-linecap="round" stroke-linejoin="round"${match[3]}>';
});

String outlined(String body) => body.isEmpty ? '' : ink(body) + body;
