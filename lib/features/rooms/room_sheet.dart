import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/links/open_outside.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'room_day.dart';
import 'room_parts.dart';
import 'room_schedule.dart';
import 'room_texts.dart';

const _portalUrl = 'https://my.nu.edu.kz/wps/myportal/student/roomBooking';
const _shortestBooking = 15;

// now is null on another day than today
Future<void> showRoomSheet(
  BuildContext context, {
  required CampusRoom room,
  required DateTime day,
  required int? now,
  bool isTrusted = true,
  LinkOpener open = openOutside,
}) => showNumerCappedSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => NumerSheetFrame(
    child: RoomSheet(
      room: room,
      day: day,
      now: now,
      isTrusted: isTrusted,
      open: open,
    ),
  ),
);

// the hours without classes and the way to the portal, which alone knows bookings
class RoomSheet extends StatelessWidget {
  const RoomSheet({
    super.key,
    required this.room,
    required this.day,
    required this.now,
    required this.isTrusted,
    required this.open,
  });

  final CampusRoom room;
  final DateTime day;
  final int? now;
  final bool isTrusted;
  final LinkOpener open;

  List<MinuteSpan> get _quiet => [
    for (final piece in RoomDay(room, day).pieces)
      if (piece.isQuiet) bookable(piece.span, now: now),
  ].where((span) => span.to - span.from >= _shortestBooking).toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSheetBar(title: room.name, hasBack: false),
        Text(
          placeText(l10n, room),
          textAlign: TextAlign.center,
          style: context.text.label,
        ),
        const SizedBox(height: NumerSpace.xl),
        if (room.isTracked)
          ..._times(context, l10n, _quiet)
        else
          _note(context, l10n.roomsPortalOnly),
        const SizedBox(height: NumerSpace.xl),
        if (room.isOnPortal)
          TextButton(
            onPressed: () => openSite(context, _portalUrl, open: open),
            child: Text(l10n.roomsOpenPortal),
          )
        else
          _note(context, l10n.roomsNotOnPortal),
      ],
    );
  }

  List<Widget> _times(
    BuildContext context,
    AppLocalizations l10n,
    List<MinuteSpan> quiet,
  ) => [
    if (quiet.isEmpty)
      _note(context, l10n.roomsNoTimeLeft)
    else
      Center(
        child: RoomState(l10n.roomsQuiet, isQuiet: true, hasColor: isTrusted),
      ),
    for (final span in quiet)
      Padding(
        padding: const EdgeInsets.only(top: NumerSpace.md),
        child: Text(
          spanText(l10n, span),
          textAlign: TextAlign.center,
          style: context.text.heading,
        ),
      ),
  ];

  Widget _note(BuildContext context, String text) =>
      Text(text, textAlign: TextAlign.center, style: context.text.meta);
}
