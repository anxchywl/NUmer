import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/monster/data/monster_chances.dart';
import 'package:numer_app/features/account/monster/monster_index.dart';
import 'package:numer_app/features/account/monster/monster_markup_builder.dart';
import 'package:numer_app/features/account/monster/monster_place.dart';
import 'package:numer_app/features/account/monster/monster_traits.dart';

// a stable hash of what a number draws
int _printOf(int number) => buildMonster(
  MonsterTraits(number),
  isLive: true,
).figure.codeUnits.fold(7, (sum, unit) => (sum * 31 + unit) & 0x3fffffff);

void main() {
  test('a saved number keeps its character', () {
    expect(monsterCount, 129024000000000);
    expect([0, 1234567, 9876543210, monsterCount - 1].map(_printOf), const [
      231337312,
      137865,
      390816350,
      619578147,
    ]);
  });

  test('seven in ten are happy', () {
    final random = Random(3);
    final tired = [
      for (var i = 0; i < 4000; i++) MonsterTraits(nextMonster(null, random)),
    ].where((traits) => traits.isTired).length;

    expect(tired / 4000, closeTo(.3, .03));
  });

  test('every table of chances adds up to a hundred', () {
    for (final chances in [
      itemChances.values,
      hatChances.values,
      themeChances.values,
    ]) {
      expect(chances.reduce((a, b) => a + b), 100);
    }
  });

  test('signs, arrests, legends and holidays stay rare', () {
    final random = Random(3);
    final drawn = [
      for (var i = 0; i < 6000; i++) MonsterTraits(nextMonster(null, random)),
    ];
    double share(bool Function(MonsterTraits traits) test) =>
        drawn.where(test).length / drawn.length;

    expect(share((traits) => traits.item == 9), closeTo(.07, .015));
    expect(share((traits) => traits.legend != null), closeTo(.06, .015));
    expect(
      share((traits) => traits.place == MonsterPlace.police),
      closeTo(.05, .015),
    );
    expect(
      share((traits) => traits.place == MonsterPlace.snow),
      closeTo(.04, .015),
    );
  });

  test('an arrested one holds nothing but the placard', () {
    final random = Random(4);
    final arrested = [
      for (var i = 0; i < 2000; i++) MonsterTraits(nextMonster(null, random)),
    ].where((traits) => traits.place == MonsterPlace.police);
    expect(arrested, isNotEmpty);
    expect(arrested.every((traits) => traits.held == null), isTrue);
    expect(arrested.every((traits) => !traits.hasBook), isTrue);
  });

  test('the next one shares no colour, body or type with the last', () {
    final random = Random(5);
    var last = nextMonster(null, random);
    for (var i = 0; i < 300; i++) {
      final next = nextMonster(last, random);
      final (old, traits) = (MonsterTraits(last), MonsterTraits(next));
      expect(traits.colour, isNot(old.colour));
      expect(traits.kind, isNot(old.kind));
      if (traits.type != null) expect(traits.type, isNot(old.type));
      last = next;
    }
  });

  test('icons, initials and broken numbers are no characters', () {
    for (final index in [null, -1, 0, 999, monsterOffset + monsterCount]) {
      expect(monsterNumberOf(index), isNull);
    }
    expect(monsterNumberOf(monsterOffset), 0);
    expect(monsterNumberOf(generateAvatarIndex()), isNotNull);
  });
}
