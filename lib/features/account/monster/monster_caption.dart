import 'package:numer_app/l10n/app_localizations.dart';

import 'data/monster_kind.dart';
import 'monster_place.dart';
import 'monster_traits.dart';

const _typeLines = 3;
const placeLines = 3;
const _luckyLines = 5;
const _tiredLines = 14;
const _events = 8;
const _music = 4;
const _headphones = 5;
const _nothing = 19;

// hats that have a line of their own
const _hats = [3, 4, 9, 10, 11, 12];

typedef MonsterCaption = ({String title, String line});

MonsterCaption captionOf(MonsterTraits traits, AppLocalizations l10n) => (
  title: l10n.avatarType(
    traits.place == MonsterPlace.police
        ? 'police'
        : traits.legend?.id ?? traits.type?.id ?? 'none',
  ),
  line: _line(traits, l10n),
);

String _line(MonsterTraits traits, AppLocalizations l10n) {
  final seed = traits.seed, type = traits.type;
  final legend = traits.legend;
  if (legend != null) return l10n.avatarThingLine(legend.id);
  if (traits.place != MonsterPlace.none) {
    return l10n.avatarThingLine(
      '${traits.place.name}${seed ~/ 10 % placeLines}',
    );
  }
  if (traits.isTired) {
    return l10n.avatarTiredLine('night${seed ~/ 10 % _tiredLines}');
  }
  final turn = seed % 4;
  if (type != null) {
    return turn == 3
        ? l10n.avatarHappyLine(type.id)
        : l10n.avatarTypeLine('${type.id}${seed % _typeLines}');
  }
  if (turn > 1) {
    return l10n.avatarHappyLine('lucky${seed ~/ 4 % _luckyLines}');
  }
  return l10n.avatarThingLine(_thing(traits));
}

String _thing(MonsterTraits traits) {
  final seed = traits.seed;
  final hasHat =
      traits.kind.head == MonsterHead.hat &&
      traits.clothes != _headphones &&
      _hats.contains(traits.hat);
  final isHolding = traits.item != _nothing;
  if (hasHat && (!isHolding || seed.isOdd)) return 'hat${traits.hat}';
  if (isHolding) return 'item${traits.item}';
  return 'event${traits.clothes == _headphones ? _music : seed % _events}';
}
