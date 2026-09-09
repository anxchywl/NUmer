import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/monster/data/monster_legends.dart';
import 'package:numer_app/features/account/monster/data/monster_types.dart';
import 'package:numer_app/features/account/monster/monster_caption.dart';
import 'package:numer_app/features/account/monster/monster_place.dart';
import 'package:numer_app/features/account/monster/monster_traits.dart';
import 'package:numer_app/l10n/app_localizations.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    final l10n = lookupAppLocalizations(Locale(locale.languageCode));

    test('every key has words of its own, $locale', () {
      final ids = [for (final type in monsterTypes) type.id];
      final legends = [for (final legend in monsterLegends) legend.id];
      final titles = [...ids, ...legends, 'police', 'none'];
      final typeLines = [
        for (final id in ids)
          for (var i = 0; i < 3; i++) l10n.avatarTypeLine('$id$i'),
      ];
      final happy = [
        for (final id in ids) l10n.avatarHappyLine(id),
        for (var i = 0; i < 5; i++) l10n.avatarHappyLine('lucky$i'),
      ];
      final tired = [
        for (var i = 0; i < 14; i++) l10n.avatarTiredLine('night$i'),
      ];
      final things = [
        for (var i = 0; i < 28; i++)
          if (i != 19) l10n.avatarThingLine('item$i'),
        for (var i = 0; i < 8; i++) l10n.avatarThingLine('event$i'),
        for (final i in [3, 4, 9, 10, 11, 12]) l10n.avatarThingLine('hat$i'),
        for (final id in legends) l10n.avatarThingLine(id),
        for (final place in MonsterPlace.values.skip(1))
          for (var i = 0; i < placeLines; i++)
            l10n.avatarThingLine('${place.name}$i'),
      ];
      expect(titles.map(l10n.avatarType).toSet(), hasLength(titles.length));
      for (final lines in [typeLines, happy, tired, things]) {
        expect(lines.toSet(), hasLength(lines.length));
      }
    });

    test('a character always has a name and a line, $locale', () {
      final random = Random(9);
      for (var i = 0; i < 1000; i++) {
        final traits = MonsterTraits(nextMonster(null, random));
        final (:title, :line) = captionOf(traits, l10n);
        expect(title, isNotEmpty);
        if (traits.legend case final legend?) {
          expect(title, l10n.avatarType(legend.id));
        }
        expect(line.length, inInclusiveRange(4, 40));
      }
    });
  }
}
