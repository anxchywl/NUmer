import 'dart:math';

import 'monster_index.dart';
import 'monster_place.dart';
import 'monster_traits.dart';

// somebody else each time the app starts, the same ones until then
final List<int> companyOfThisStart = generateCompany(3, Random());

// avatar indexes of characters that all do something, each of them another thing
List<int> generateCompany(int count, Random random) {
  final company = <MonsterTraits>[];
  int? last;
  while (company.length < count) {
    final next = MonsterTraits(last = nextMonster(last, random));
    final isIdle = next.place == MonsterPlace.none && next.held == null;
    if (isIdle || company.any((other) => _isAlike(next, other))) continue;
    company.add(next);
  }
  return [for (final traits in company) monsterOffset + traits.number];
}

bool _isAlike(MonsterTraits one, MonsterTraits other) =>
    one.colour == other.colour ||
    one.kind == other.kind ||
    one.place == other.place && one.item == other.item;
