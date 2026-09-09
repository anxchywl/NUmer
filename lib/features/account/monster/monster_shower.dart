import 'dart:math' as math;

import 'monster_clock.dart';
import 'monster_markup.dart';

const _water = '#A9DBF7';
const _grout = 'rgba(255,255,255,.13)';
const _metal = '#C3CCD8';
const _metalShade = '#8D98AA';
const _foamShade = '#DCEBF5';

// a wide open mouth for the long notes
final _mouth =
    egg(0, 7, 13, 15, inkColour) +
    fill('M-10-1Q0-9 10-1 6 3 0 3-6 3-10-1z', whiteColour) +
    egg(0, 16, 8, 5, pinkColour);

String singing({required bool isLive}) => isLive
    ? '<g>${loop('scale', '1 1;.72 .5;1.08 1.1;.8 .72;1.1 1.05;1 1', 1.9)}'
          '$_mouth</g>'
    : _mouth;

final swaying = loop('rotate', '-2.6;2.6;-2.6', 1.9);

final showerBack = _tiles + _drops(const [(106, 82), (124, 128)]);

final showerFront =
    _drops(const [(136, 168)]) + outlined(_head) + _bubbles + outlined(_foam);

// half of the round picture at this distance from its middle
double _reach(num distance) => math.sqrt(97 * 97 - distance * distance);

final _tiles = [
  for (final at in [28, 76, 124, 172])
    () {
      final from = r1(100 - _reach(at - 100)), to = r1(100 + _reach(at - 100));
      return line('M$from ${at}H${to}M$at ${from}V$to', _grout, 2);
    }(),
].join();

final _head =
    line('M119 12V-8', _metalShade, 7) +
    pill(114, 6, 10, 14, _metalShade, 3) +
    soft('M92 32C96 14 142 14 146 32z', _metal, 4) +
    pill(90, 30, 58, 7, _metalShade, 3.5);

// from a hole of the shower head to the floor
String _drops(List<(int, int)> ways) => [
  for (final (i, (from, to)) in ways.indexed)
    for (final phase in [0, .4])
      '<g>${loop('translate', '$from 40;$to 196', .8, phase + i * .13)}'
          '${line('M0 0l${r1((to - from) / 13)} 12', _water, 3.6)}</g>',
].join();

final _bubbles = [
  for (final (i, (x, size)) in [(34, 6), (166, 7)].indexed)
    '<g opacity="0"><animate attributeName="opacity" values="0;1;1;0" '
        'dur="4s" begin="-${n(i * 1.1)}s" repeatCount="indefinite"/>'
        '<g>${loop('translate', '$x 170;${x + 6} 130;${x - 3} 92;$x 60', 4, i * 1.1)}'
        '${dot(0, 0, size, 'rgba(255,255,255,.45)')}'
        '${dot(-size * .3, -size * .3, size * .3, whiteColour)}</g></g>',
].join();

final _foam = [
  for (final (x, y, size) in [
    (22, 190, 17),
    (48, 194, 18),
    (74, 199, 16),
    (100, 201, 17),
    (127, 199, 17),
    (153, 194, 18),
    (179, 189, 17),
  ])
    dot(x, y, size, whiteColour) + egg(x + 3, y + 6, size * .5, 4, _foamShade),
].join();
