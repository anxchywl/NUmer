import 'dart:math';

import 'monster_traits.dart';

// an avatar index above every icon is a character, app versions
// without characters show the initials for it
const monsterOffset = 1000;

int? monsterNumberOf(int? avatarIndex) {
  if (avatarIndex == null) return null;
  final number = avatarIndex - monsterOffset;
  return number >= 0 && number < monsterCount ? number : null;
}

// a new character, never like the one before
int generateAvatarIndex([int? before]) =>
    monsterOffset + nextMonster(monsterNumberOf(before), Random());
