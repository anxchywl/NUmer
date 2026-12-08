import 'package:flutter/widgets.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import 'group_face_data.dart';

String mateName(AppLocalizations l10n, GroupMate mate) {
  if (mate.isYou) return l10n.youMember;
  return mate.name.isEmpty ? l10n.memberFallbackName : mate.name;
}

// both sides are cut to minutes first, so the gap is what the numbers show
String gapText(AppLocalizations l10n, GroupFaceData data) {
  final rival = data.rival;
  if (rival == null) return l10n.homeGroupAlone;
  final name = mateName(l10n, rival);
  final gap = data.you.minutes - rival.minutes;
  if (gap == 0) return l10n.homeGroupLevel(name);
  final time = formatDuration(l10n, gap.abs() * 60);
  return gap > 0
      ? l10n.homeGroupAhead(time, name)
      : l10n.homeGroupBehind(time, name);
}

// leaves the minutes unit out to fit under an avatar
String shortTime(AppLocalizations l10n, GroupMate mate) {
  final hours = mate.minutes ~/ 60;
  final minutes = mate.minutes % 60;
  if (hours == 0 || minutes == 0) return formatDuration(l10n, mate.seconds);
  return l10n.homeGroupHoursShort(hours, '$minutes'.padLeft(2, '0'));
}

String mateLabel(AppLocalizations l10n, GroupMate mate) => [
  mateName(l10n, mate),
  if (mate.rank case final rank?) rankText(l10n, rank),
  formatDuration(l10n, mate.seconds),
].join(', ');

String rankText(AppLocalizations l10n, int rank) =>
    '$rank${rankSuffix(l10n, rank)}';

String rankSuffix(AppLocalizations l10n, int rank) =>
    l10n.homeGroupRankSuffix(rankForm(l10n.localeName, rank));

// the digits of a duration large and its units small, in any language
class BigDuration extends StatelessWidget {
  const BigDuration(this.text, {super.key, required this.digits, this.units});

  final String text;
  final TextStyle digits;
  final TextStyle? units;

  static final _parts = RegExp(r'\d+|\D+');

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: units,
      children: [
        for (final part in _parts.allMatches(text))
          TextSpan(
            text: part[0],
            style: int.tryParse(part[0]!) == null ? null : digits,
          ),
      ],
    ),
    maxLines: 1,
    softWrap: false,
  );
}
