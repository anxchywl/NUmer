import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'room_day.dart';
import 'room_parts.dart';
import 'room_schedule.dart';
import 'room_texts.dart';

// where a block has no classes this minute
class RoomsNow extends StatelessWidget {
  const RoomsNow({
    super.key,
    required this.title,
    required this.rooms,
    required this.day,
    required this.minute,
    required this.onOpen,
    this.isDayOff = false,
  });

  final String title;
  final List<CampusRoom> rooms;
  final DateTime day;
  final int minute;
  final ValueChanged<CampusRoom> onOpen;

  // every room is quiet all day, so no line says until when
  final bool isDayOff;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final block = BlockNow(rooms, day, minute);
    // a room that can be booked is the better advice
    final best =
        block.quiet.where((day) => day.room.isOnPortal).firstOrNull ??
        block.quiet.firstOrNull;
    final rest = block.quiet.where((day) => day != best);
    final bookable = rest.where((day) => day.room.isOnPortal);
    final others = rest.where((day) => !day.room.isOnPortal);
    final canBook = best?.room.isOnPortal ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (best == null)
          RoomsPlain(l10n.roomsAllBusy)
        else
          _best(context, l10n, best),
        for (final (title, list) in [
          (l10n.roomsAlsoQuiet, bookable),
          (canBook ? l10n.roomsQuietOnly : l10n.roomsAlsoQuiet, others),
        ])
          if (list.isNotEmpty) ...[
            RoomHeading(title),
            for (final room in list)
              _line(
                context,
                l10n,
                room,
                isDayOff ? null : quietText(l10n, room, minute),
              ),
          ],
        if (block.soon.isNotEmpty) RoomHeading(l10n.roomsSoon),
        for (final room in block.soon)
          _line(
            context,
            l10n,
            room,
            l10n.roomsFrom(clockText(room.busyUntil(minute)!)),
          ),
      ],
    );
  }

  Widget _line(
    BuildContext context,
    AppLocalizations l10n,
    RoomDay day,
    String? time,
  ) => RoomLine(
    title: day.room.shortName,
    subtitle: l10n.roomsSeats(day.room.seats),
    trailing: time == null
        ? const RoomArrow()
        : Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: Text(
              time,
              textAlign: TextAlign.end,
              style: context.text.itemStrong,
            ),
          ),
    onTap: () => onOpen(day.room),
  );

  // stands like the GPA on Study
  Widget _best(BuildContext context, AppLocalizations l10n, RoomDay day) =>
      NumerPressable(
        onTap: () => onOpen(day.room),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            roomsSide,
            NumerSpace.xxl,
            roomsSide,
            NumerSpace.lg,
          ),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.heading,
              ),
              const SizedBox(height: NumerSpace.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  day.room.shortName,
                  style: context.text.figureLarge.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              Text(
                [
                  if (!isDayOff) quietText(l10n, day, minute),
                  l10n.roomsSeats(day.room.seats),
                ].join(', '),
                textAlign: TextAlign.center,
                style: context.text.label.copyWith(fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
      );
}
