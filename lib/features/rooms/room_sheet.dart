import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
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
  LinkOpener open = openOutside,
}) => showNumerCappedSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => NumerSheetFrame(
    child: RoomSheet(room: room, day: day, now: now, open: open),
  ),
);

class RoomSheet extends StatefulWidget {
  const RoomSheet({
    super.key,
    required this.room,
    required this.day,
    required this.now,
    required this.open,
  });

  final CampusRoom room;
  final DateTime day;
  final int? now;
  final LinkOpener open;

  @override
  State<RoomSheet> createState() => _RoomSheetState();
}

class _RoomSheetState extends State<RoomSheet> {
  MinuteSpan? _picked;

  void _pick(MinuteSpan? span) => setState(() => _picked = span);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final picked = _picked;
    return NumerSheetStepsScope(
      onBack: picked == null ? null : () => _pick(null),
      child: AnimatedSize(
        duration: NumerMotion.of(context, NumerMotion.slow),
        curve: NumerMotion.enter,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: !widget.room.isTracked
              ? _request(context, l10n, null)
              : picked == null
              ? _day(context, l10n)
              : _request(context, l10n, picked),
        ),
      ),
    );
  }

  List<Widget> _day(BuildContext context, AppLocalizations l10n) {
    final room = widget.room;
    return [
      NumerSheetBar(title: room.name, hasBack: false),
      Text(
        placeText(l10n, room),
        textAlign: TextAlign.center,
        style: context.text.label,
      ),
      const SizedBox(height: NumerSpace.xl),
      for (final piece in RoomDay(room, widget.day).pieces)
        _piece(context, l10n, piece),
      const SizedBox(height: NumerSpace.lg),
      Text(
        room.isOnPortal ? l10n.roomsPickTime : l10n.roomsNotOnPortal,
        textAlign: TextAlign.center,
        style: context.text.meta,
      ),
    ];
  }

  Widget _piece(BuildContext context, AppLocalizations l10n, DayPiece piece) {
    final scheme = Theme.of(context).colorScheme;
    final free = bookable(piece.span, now: widget.now);
    final isOver = piece.span.to <= (widget.now ?? 0);
    final canBook =
        piece.isQuiet &&
        widget.room.isOnPortal &&
        free.to - free.from >= _shortestBooking;
    final muted = isOver || !piece.isQuiet;
    return NumerPressable(
      onTap: canBook ? () => _pick(free) : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(
              child: Text(
                spanText(l10n, piece.span),
                style: context.text.item.copyWith(
                  color: muted ? scheme.onSurfaceVariant : null,
                ),
              ),
            ),
            Text(
              piece.isQuiet ? l10n.roomsQuiet : l10n.roomsBusy,
              style: context.text.itemStrong.copyWith(
                color: muted ? scheme.onSurfaceVariant : scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // the portal takes no values from a link, so they stay in sight and on the clipboard
  List<Widget> _request(
    BuildContext context,
    AppLocalizations l10n,
    MinuteSpan? span,
  ) {
    final date = DateFormat('dd.MM.yyyy').format(widget.day);
    final time = span == null ? null : spanText(l10n, span);
    return [
      NumerSheetBar(
        title: l10n.roomsRequest,
        hasBack: span != null,
        onBack: () => _pick(null),
      ),
      const SizedBox(height: NumerSpace.lg),
      for (final (title, value) in [
        (l10n.roomsRequestRoom, widget.room.name),
        (l10n.roomsRequestDate, date),
        if (time != null) (l10n.roomsRequestTime, time),
      ])
        NumerValueRow(title: title, value: value, onTap: null),
      const SizedBox(height: NumerSpace.sm),
      Text(l10n.roomsRequestNote, style: context.text.meta),
      const SizedBox(height: NumerSpace.xl),
      FilledButton(
        onPressed: () => openSite(context, _portalUrl, open: widget.open),
        child: Text(l10n.roomsOpenPortal),
      ),
      TextButton(
        onPressed: () =>
            _copy(l10n, [widget.room.name, date, ?time].join(', ')),
        child: Text(l10n.groupCopyCode),
      ),
    ];
  }

  Future<void> _copy(AppLocalizations l10n, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showNumerMessage(context, l10n.copiedToClipboard);
  }
}
