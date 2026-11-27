import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/links/open_outside.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import 'block_line.dart';
import 'room_day.dart';
import 'room_parts.dart';
import 'room_schedule.dart';
import 'room_schedule_source.dart';
import 'room_sheet.dart';
import 'room_texts.dart';
import 'rooms_day_grid.dart';
import 'rooms_now.dart';

const _blockKey = 'rooms_block_v1';
const _tick = Duration(seconds: 20);
const _trusted = Duration(days: 3);
const _askAgain = Duration(hours: 1);

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({
    super.key,
    this.source = const FirestoreRoomSchedule(),
    this.now = DateTime.now,
    this.open = openOutside,
  });

  final RoomScheduleSource source;
  final DateTime Function() now;
  final LinkOpener open;

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  RoomSchedule? _schedule;
  String? _block;

  // null while the rooms of this minute are shown
  DateTime? _day;
  late DateTime _askedAt = widget.now();
  late ({DateTime day, int minute}) _now = campusTime(widget.now());
  late final Timer _clock = Timer.periodic(_tick, (_) => _follow());

  @override
  void initState() {
    super.initState();
    _clock;
    unawaited(_load());
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  void _follow() {
    final now = campusTime(widget.now());
    if (now != _now) setState(() => _now = now);
    // as a tab the screen can stay open for days
    if (widget.now().difference(_askedAt) >= _askAgain) unawaited(_refresh());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await widget.source.saved();
    if (!mounted) return;
    setState(() {
      _block = prefs.getString(_blockKey);
      _schedule = saved;
    });
    await _refresh();
  }

  Future<void> _refresh() async {
    _askedAt = widget.now();
    final latest = await widget.source.latest();
    final shown = _schedule;
    if (!mounted || latest == null || shown == null) return;
    if (latest.checkedAt.isAfter(shown.checkedAt)) {
      setState(() => _schedule = latest);
    }
  }

  Future<void> _choose(String block) async {
    setState(() => _block = block);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_blockKey, block);
  }

  void _turnView(RoomSchedule schedule) => setState(
    () => _day = _day == null
        ? schedule.nextClassDay(_now.day) ?? _now.day
        : null,
  );

  void _open(CampusRoom room, DateTime day) => showRoomSheet(
    context,
    room: room,
    day: day,
    now: day == _now.day ? _now.minute : null,
    open: widget.open,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final schedule = _schedule;
    final hasDays = schedule?.nextClassDay(_now.day) != null;
    return NumerScrollPage(
      title: NumerFittedTitle(l10n.moduleRoomsTitle),
      actions: [
        if (schedule != null && hasDays)
          NumerIconAction(
            icon: Icon(
              _day == null
                  ? Icons.calendar_today_outlined
                  : Icons.schedule_rounded,
            ),
            tooltip: _day == null ? l10n.roomsShowDay : l10n.roomsShowNow,
            onPressed: () => _turnView(schedule),
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: schedule == null
              ? const NumerPending(child: NumerSkeleton(rows: 6))
              : _content(context, l10n, schedule),
        ),
        SliverPadding(
          padding: EdgeInsets.only(bottom: tabBarClearance(context)),
        ),
      ],
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    RoomSchedule schedule,
  ) {
    final day = _day ?? _now.day;
    final term = schedule.termOn(day) ?? schedule.terms.firstOrNull;
    final blocks = term == null ? <String>[] : RoomSchedule.blocksOf(term);
    final known = [...blocks, libraryBlock];
    final block = known.contains(_block) ? _block! : known.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlockLine(blocks: blocks, selected: block, onSelect: _choose),
        if (block == libraryBlock)
          LibraryRooms(open: widget.open)
        else ...[
          if (_day != null) _turner(schedule, day),
          ..._rooms(context, l10n, schedule, day, [
            for (final room in term!.rooms)
              if (room.block == block) room,
          ]),
        ],
      ],
    );
  }

  Widget _turner(RoomSchedule schedule, DateTime day) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
    child: RoomDayTurner(
      day: day,
      first: _now.day,
      last: schedule.lastDay!,
      onTurn: (day) => setState(() => _day = day),
    ),
  );

  List<Widget> _rooms(
    BuildContext context,
    AppLocalizations l10n,
    RoomSchedule schedule,
    DateTime day,
    List<CampusRoom> rooms,
  ) {
    switch (schedule.kindOf(day)) {
      case CampusDayKind.exams:
        return [NumerPending(child: RoomsPlain(l10n.roomsExams))];
      case CampusDayKind.off:
        final next = schedule.nextClassDay(day);
        return [
          NumerPending(
            child: RoomsPlain(
              next == null
                  ? l10n.roomsNoClasses
                  : l10n.roomsNoClassesUntil(dayText(context, next)),
            ),
          ),
        ];
      case CampusDayKind.classes:
        final isNow = _day == null;
        final tracked = rooms.where((room) => room.isTracked).toList();
        final untracked = rooms.where((room) => !room.isTracked);
        return [
          if (isNow)
            RoomsNow(
              rooms: tracked,
              day: day,
              minute: _now.minute,
              onOpen: (room) => _open(room, day),
            )
          else ...[
            RoomsDayGrid(
              rooms: tracked,
              day: day,
              minute: day == _now.day ? _now.minute : null,
              onOpen: (room) => _open(room, day),
            ),
            RoomNote(l10n.roomsLegend),
          ],
          if (untracked.isNotEmpty) RoomHeading(l10n.roomsPortalOnly),
          for (final room in untracked)
            RoomLine(
              title: room.shortName,
              trailing: const RoomArrow(),
              onTap: () => _open(room, day),
            ),
          RoomNote(_source(context, l10n, schedule)),
        ];
    }
  }

  String _source(
    BuildContext context,
    AppLocalizations l10n,
    RoomSchedule schedule,
  ) {
    final date = dayText(context, campusTime(schedule.checkedAt).day);
    return widget.now().difference(schedule.checkedAt) > _trusted
        ? l10n.roomsSourceOld(date)
        : l10n.roomsSource(date);
  }
}
