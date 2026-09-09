import 'dart:ui';
import 'monster_night.dart';
import 'monster_place.dart';
import 'monster_traits.dart';

// skin, its shade, belly, dark, backdrop, clothes, cream
const _palettes = [
  ['DE6F3C', 'B24F22', 'F3C9A6', '6E2B0E', '23405A', 'E9B44C', 'F6EBD6'],
  ['D9A32B', 'AE7A10', 'F3DFA6', '694603', '39477A', 'C9484E', 'F6EBD6'],
  ['5E9A52', '417438', 'CDE0B4', '1F4419', 'EBCB8B', '5B4A8A', 'F0C95A'],
  ['24907F', '146B5E', 'B5DDCF', '08403A', 'EFA285', '33415E', 'F6EBD6'],
  ['3F86C2', '28639A', 'BBD8EC', '123C64', 'EFC05A', 'B8434B', 'F6EBD6'],
  ['5361C4', '3B469A', 'C6CCEF', '20285F', 'EDA06E', '2B2F45', 'F0C95A'],
  ['7E58C2', '5D3D9A', 'D6C8EE', '352060', 'B5D19A', 'E08A34', 'F6EBD6'],
  ['B65390', '8C376B', 'EBC5DC', '531B3E', '2C4C55', '4BA08D', 'F6EBD6'],
  ['C24A4E', '953237', 'EFC0B8', '571619', 'B9D3CB', '364C86', 'F0C95A'],
  ['8FA43A', '6B7D23', 'DDE4AE', '3B460C', '4B3D6E', 'D06A8C', 'F6EBD6'],
];
const _night = '14101F';
const _backdrop = 4;
const _clothes = 5;

// 8 is the shade of the clothes
const _clothesShade = 8;

final _shared = <String, Color>{};

Color _hex(String digits) => _shared[digits] ??= Color(
  int.parse(
    'FF${digits.length == 3 ? [for (final d in digits.split('')) '$d$d'].join() : digits}',
    radix: 16,
  ),
);

class MonsterPalette {
  MonsterPalette.of(MonsterTraits traits) {
    final digits = [..._palettes[traits.colour]];
    final tones = traits.legend?.tones ?? traits.kind.tones;
    if (tones != null) digits.setAll(0, tones.split(' '));
    final cloth = traits.legend?.cloth;
    if (cloth != null) digits[_clothes] = cloth;
    _colors = [for (final value in digits) _hex(value)];
  }

  late final List<Color> _colors;

  Color get backdrop => _colors[_backdrop];

  // the police and the night look the same to everybody
  Color backdropOf(MonsterTraits traits) => switch (traits.place) {
    MonsterPlace.police => read(wallColour),
    MonsterPlace.night => read(nightColour),
    _ => backdrop,
  };

  // {5}, #1F1B2B or rgba(255,40,50,.3)
  Color read(String value) {
    if (value.startsWith('#')) return _hex(value.substring(1));
    if (value.startsWith('{')) {
      final index = int.parse(value.substring(1, 2));
      return index == _clothesShade
          ? Color.lerp(_hex(_night), _colors[_clothes], .72)!
          : _colors[index];
    }
    final [r, g, b, opacity] = value
        .substring('rgba('.length, value.length - 1)
        .split(',')
        .map(double.parse)
        .toList();
    return Color.fromRGBO(r.toInt(), g.toInt(), b.toInt(), opacity);
  }
}
