import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'room_day.dart';
import 'room_parts.dart';
import 'room_schedule.dart';
import 'room_texts.dart';

const _nameWidth = 84.0;
const _rowHeight = 52.0;
const _barHeight = 28.0;
const _hours = [8, 12, 16, 20];
const _hourWidth = 48.0;

// one day of a block, the time without classes is filled
class RoomsDayGrid extends StatelessWidget {
  const RoomsDayGrid({
    super.key,
    required this.rooms,
    required this.day,
    required this.onOpen,
    this.minute,
  });

  final List<CampusRoom> rooms;
  final DateTime day;

  // now, only on the day of today
  final int? minute;
  final ValueChanged<CampusRoom> onOpen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: roomsSide),
    child: LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth - _nameWidth;
        double place(int at) =>
            (at.clamp(roomDayStart, roomDayEnd) - roomDayStart) /
            (roomDayEnd - roomDayStart) *
            width;
        final now = minute;
        return Column(
          children: [
            _scale(context, place),
            Stack(
              children: [
                Column(
                  children: [
                    for (final room in rooms)
                      _row(context, RoomDay(room, day), place),
                  ],
                ),
                if (now != null && now > roomDayStart && now < roomDayEnd)
                  Positioned(
                    left: _nameWidth + place(now) - 1,
                    top: 0,
                    bottom: 0,
                    width: 2,
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );

  Widget _scale(BuildContext context, double Function(int) place) =>
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: SizedBox(
          height: NumerSpace.xl,
          child: Stack(
            children: [
              for (final hour in _hours)
                Positioned(
                  left:
                      _nameWidth +
                      place(hour * 60) -
                      (hour == _hours.first ? 0 : _hourWidth / 2),
                  width: _hourWidth,
                  child: Text(
                    clockText(hour * 60),
                    textAlign: hour == _hours.first
                        ? TextAlign.start
                        : TextAlign.center,
                    style: context.text.micro,
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _row(BuildContext context, RoomDay room, double Function(int) place) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final now = minute;
    final isBusy = now != null && !room.isQuietAt(now);
    final quiet = [
      for (final piece in room.pieces)
        if (piece.isQuiet) piece.span,
    ];
    return NumerPressable(
      semanticLabel: [
        room.room.name,
        l10n.roomsSeats(room.room.seats),
        l10n.roomsQuiet,
        for (final span in quiet) spanText(l10n, span),
      ].join(', '),
      onTap: () => onOpen(room.room),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _rowHeight),
        child: Row(
          children: [
            SizedBox(
              width: _nameWidth,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: NumerSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      // joined rooms break after the slash
                      room.room.shortName.replaceAll('/', '/\u200b'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.itemStrong.copyWith(
                        color: isBusy ? scheme.onSurfaceVariant : null,
                      ),
                    ),
                    Text(
                      l10n.roomsSeats(room.room.seats),
                      style: context.text.micro,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: _barHeight,
                child: Stack(
                  children: [
                    for (final span in quiet)
                      Positioned(
                        left: place(span.from) + 1,
                        width: place(span.to) - place(span.from) - 2,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(NumerRadius.sm),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// the day between two arrows
class RoomDayTurner extends StatelessWidget {
  const RoomDayTurner({
    super.key,
    required this.day,
    required this.first,
    required this.last,
    required this.onTurn,
  });

  final DateTime day;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onTurn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const step = Duration(days: 1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
      child: Row(
        children: [
          _arrow(
            context,
            Icons.chevron_left_rounded,
            l10n.roomsDayBefore,
            day.isAfter(first) ? day.subtract(step) : null,
          ),
          Expanded(
            child: Text(
              weekdayText(context, day),
              textAlign: TextAlign.center,
              style: context.text.itemStrong,
            ),
          ),
          _arrow(
            context,
            Icons.chevron_right_rounded,
            l10n.roomsDayAfter,
            day.isBefore(last) ? day.add(step) : null,
          ),
        ],
      ),
    );
  }

  Widget _arrow(
    BuildContext context,
    IconData icon,
    String tooltip,
    DateTime? to,
  ) {
    final color = Theme.of(context).colorScheme.primary;
    return NumerIconAction(
      icon: Icon(
        icon,
        color: to == null ? color.withValues(alpha: 0.38) : color,
      ),
      tooltip: tooltip,
      onPressed: to == null ? null : () => onTurn(to),
    );
  }
}
