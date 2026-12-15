import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'room_day.dart';
import 'room_parts.dart';
import 'room_schedule.dart';
import 'room_texts.dart';

// the rooms of a block this minute, those without a class first
class RoomsNow extends StatelessWidget {
  const RoomsNow({
    super.key,
    required this.rooms,
    required this.day,
    required this.minute,
    required this.onOpen,
    this.isDayOff = false,
    this.isTrusted = true,
  });

  final List<CampusRoom> rooms;
  final DateTime day;
  final int minute;
  final ValueChanged<CampusRoom> onOpen;

  // every room is quiet all day, so no line says until when
  final bool isDayOff;
  final bool isTrusted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final block = BlockNow(rooms, day, minute);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final room in block.quiet)
          _line(
            l10n,
            room.room,
            isDayOff ? l10n.roomsQuiet : quietText(l10n, room, minute),
            isQuiet: true,
          ),
        for (final room in block.busy)
          _line(
            l10n,
            room.room,
            l10n.roomsBusyUntil(clockText(room.busyUntil(minute)!)),
            isQuiet: false,
          ),
      ],
    );
  }

  Widget _line(
    AppLocalizations l10n,
    CampusRoom room,
    String state, {
    required bool isQuiet,
  }) => RoomLine(
    title: room.shortName,
    subtitle: [
      l10n.roomsSeats(room.seats),
      if (!room.isOnPortal) l10n.roomsNotBookable,
    ].join(', '),
    trailing: Align(
      alignment: AlignmentDirectional.centerEnd,
      heightFactor: 1,
      child: DefaultTextStyle.merge(
        textAlign: TextAlign.end,
        child: RoomState(state, isQuiet: isQuiet, hasColor: isTrusted),
      ),
    ),
    onTap: () => onOpen(room),
  );
}
