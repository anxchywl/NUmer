import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/monster/monster_company.dart';
import 'package:numer_app/features/account/monster/monster_index.dart';
import 'package:numer_app/features/account/monster/monster_place.dart';
import 'package:numer_app/features/account/monster/monster_traits.dart';

void main() {
  test('everybody in a company does something of their own', () {
    for (var seed = 0; seed < 200; seed++) {
      final company = [
        for (final index in generateCompany(3, Random(seed)))
          MonsterTraits(monsterNumberOf(index)!),
      ];

      expect(company.map((one) => one.colour).toSet(), hasLength(3));
      expect(company.map((one) => one.kind).toSet(), hasLength(3));
      expect(company.map((one) => (one.place, one.item)).toSet(), hasLength(3));
      for (final one in company) {
        expect(one.place != MonsterPlace.none || one.held != null, isTrue);
      }
    }
  });

  test('another start brings other characters', () {
    expect(generateCompany(3, Random(1)), isNot(generateCompany(3, Random(2))));
    expect(companyOfThisStart, same(companyOfThisStart));
  });
}
