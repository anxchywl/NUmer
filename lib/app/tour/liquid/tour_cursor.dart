import 'dart:ui';

// a plain cursor, a little uneven as if drawn by hand
const _corners = [
  Offset(10.5, 34),
  Offset(-1, -1.5),
  Offset(33.5, 12),
  Offset(17.5, 17),
];
const _bows = [0.9, -0.7, 0.6, 0.5];
const _steps = 24;
const _softness = 4;

// a soft arrow whose tip stands on the point, drawn clockwise like the drop
Path tourCursor(Offset tip) {
  var ring = [
    for (var i = 0; i < _corners.length; i++)
      ..._side(_corners[i], _corners[(i + 1) % _corners.length], _bows[i]),
  ];
  for (var pass = 0; pass < _softness; pass++) {
    ring = [
      for (var i = 0; i < ring.length; i++)
        (ring[(i + ring.length - 1) % ring.length] +
                ring[i] * 2 +
                ring[(i + 1) % ring.length]) /
            4,
    ];
  }
  return (Path()..addPolygon(ring, true)).shift(tip);
}

List<Offset> _side(Offset from, Offset to, double bow) {
  final along = to - from;
  final out = Offset(along.dy, -along.dx) / along.distance * bow;
  return [
    for (var i = 0; i < _steps; i++)
      from +
          along * (i / _steps) +
          out * (4 * i * (_steps - i) / _steps / _steps),
  ];
}
