import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/monster/data/monster_chances.dart';
import 'package:numer_app/features/account/monster/data/monster_kinds_1.dart';
import 'package:numer_app/features/account/monster/data/monster_kinds_things.dart';
import 'package:numer_app/features/account/monster/data/monster_kinds_winter.dart';
import 'package:numer_app/features/account/monster/data/monster_legends.dart';
import 'package:numer_app/features/account/monster/data/monster_rewards.dart';
import 'package:numer_app/features/account/monster/data/monster_subcultures.dart';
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
    for (final (number, kind, hat, clothes, item) in [
      (0, monsterKinds1.first, 19, 4, 0),
      (80, monsterKinds1[8], 3, 3, 19),
      (1234567, monsterKinds1.first, 19, 7, 4),
      (9876543210, thingKinds[5], 19, 7, 19),
      (monsterCount - 1, winterKinds.last, 19, 0, 19),
    ]) {
      final traits = MonsterTraits(number);
      expect(
        (traits.kind, traits.hat, traits.clothes, traits.item),
        (kind, hat, clothes, item),
        reason: '$number',
      );
    }
  });

  test('the live drawings match their snapshots', () {
    expect([0, 1234567, 9876543210, monsterCount - 1].map(_printOf), const [
      1045472787,
      270372393,
      237344758,
      12957326,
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
    expect(
      share((traits) => monsterLegends.contains(traits.legend)),
      closeTo(.06, .015),
    );
    expect(
      share((traits) => monsterSubcultures.contains(traits.legend)),
      closeTo(.06, .015),
    );
    expect(
      share((traits) => traits.place == MonsterPlace.police),
      closeTo(.05, .015),
    );
    expect(
      share((traits) => traits.place == MonsterPlace.snow),
      closeTo(.04, .015),
    );
    for (final place in [
      MonsterPlace.shower,
      MonsterPlace.night,
      MonsterPlace.desk,
    ]) {
      expect(
        share((traits) => traits.place == place),
        closeTo(.04, .015),
        reason: place.name,
      );
    }
  });

  test('the sleeping and the busy hold nothing', () {
    final random = Random(8);
    final drawn = [
      for (var i = 0; i < 3000; i++) MonsterTraits(nextMonster(null, random)),
    ];
    for (final place in [MonsterPlace.night, MonsterPlace.desk]) {
      final some = drawn.where((traits) => traits.place == place);
      expect(some, isNotEmpty);
      expect(some.every((traits) => traits.held == null), isTrue);
      expect(some.every((traits) => !traits.hasBook), isTrue);
    }
  });

  test('a figure has two things at most and a busy one has one', () {
    final random = Random(9);
    for (var i = 0; i < 3000; i++) {
      final traits = MonsterTraits(nextMonster(null, random));
      if (traits.legend != null) continue;
      final things = [
        traits.worn != null,
        traits.clothes != 0,
        traits.held != null || traits.hasBook,
      ].where((has) => has).length;
      final isBusy = traits.kind.isBusy || traits.kind.isPlain;
      // the hat of a scene comes with it
      final isScene = traits.place != MonsterPlace.none;
      expect(
        things,
        lessThanOrEqualTo(isBusy && !isScene ? 1 : 2),
        reason: '${traits.number}',
      );
    }
  });

  test('nobody showers dressed', () {
    final random = Random(6);
    final washing = [
      for (var i = 0; i < 2000; i++) MonsterTraits(nextMonster(null, random)),
    ].where((traits) => traits.place == MonsterPlace.shower);
    expect(washing, isNotEmpty);
    expect(washing.every((traits) => traits.clothes == 0), isTrue);
    expect(washing.every((traits) => traits.legend == null), isTrue);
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

  test('a reward keeps its number and is never generated', () {
    for (final (at, reward) in monsterRewards.indexed) {
      final number = monsterNumberOf(rewardAvatarIndex(at))!;
      expect(MonsterTraits(number).kind, same(reward.kind));
      expect(MonsterTraits(number).isBare, isTrue);
      expect(MonsterTraits(number).isTired, isFalse);
      expect(MonsterTraits(number).place, MonsterPlace.none);
    }
    expect(
      [for (final reward in monsterRewards) (reward.from, reward.id)],
      [(7, 'comet'), (30, 'planet'), (100, 'galaxy'), (365, 'sun')],
    );
  });

  test('icons, initials and broken numbers are no characters', () {
    for (final index in [
      null,
      -1,
      0,
      999,
      rewardAvatarIndex(monsterRewards.length),
    ]) {
      expect(monsterNumberOf(index), isNull);
    }
    expect(monsterNumberOf(monsterOffset), 0);
    expect(monsterNumberOf(generateAvatarIndex()), isNotNull);
  });
}
