import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'room_day.dart';
import 'room_schedule.dart';

String clockText(int minute) =>
    '${minute ~/ 60}:${'${minute % 60}'.padLeft(2, '0')}';

String quietText(AppLocalizations l10n, RoomDay room, int minute) =>
    switch (room.quietUntil(minute)) {
      final until? => l10n.roomsQuietUntil(clockText(until)),
      null => l10n.roomsQuietLater,
    };

String spanText(AppLocalizations l10n, MinuteSpan span) =>
    l10n.roomsSpan(clockText(span.from), clockText(span.to));

String blockName(AppLocalizations l10n, String block) =>
    block == RoomSchedule.hallBlock ? l10n.roomsHalls : block;

String placeText(AppLocalizations l10n, CampusRoom room) => [
  if (room.block == RoomSchedule.hallBlock)
    l10n.roomsHalls
  else
    l10n.roomsBlock(room.block),
  if (room.seats > 0) l10n.roomsSeats(room.seats),
].join(', ');

String dayText(BuildContext context, DateTime day) =>
    DateFormat.MMMMd(Localizations.localeOf(context).languageCode).format(day);

String weekdayText(BuildContext context, DateTime day) =>
    toBeginningOfSentenceCase(
      DateFormat.MMMMEEEEd(
        Localizations.localeOf(context).languageCode,
      ).format(day),
    );
