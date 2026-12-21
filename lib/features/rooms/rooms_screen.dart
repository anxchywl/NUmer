import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/campus/campus_time.dart';
import 'package:numer_app/core/links/open_outside.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tour_mark.dart';

import 'block_line.dart';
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
    this.initialBlock,
    this.rememberBlock = true,
  });

  final RoomScheduleSource source;
  final DateTime Function() now;
  final LinkOpener open;
  final String? initialBlock;
  final bool rememberBlock;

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
    final prefs = widget.rememberBlock
        ? await SharedPreferences.getInstance()
        : null;
    final saved = await widget.source.saved();
    if (!mounted) return;
    setState(() {
      _block = prefs?.getString(_blockKey) ?? widget.initialBlock;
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
    if (!widget.rememberBlock) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_blockKey, block);
  }

  // during exams the timetable says nothing about today
  void _turnView(RoomSchedule schedule) => setState(
    () => _day = _day != null
        ? null
        : schedule.kindOf(_now.day) == CampusDayKind.exams
        ? schedule.nextClassDay(_now.day)
        : _now.day,
  );

  bool get _isTrusted =>
      widget.now().difference(_schedule!.checkedAt) <= _trusted;

  void _open(CampusRoom room, DateTime day) => showRoomSheet(
    context,
    room: room,
    day: day,
    now: day == _now.day ? _now.minute : null,
    isTrusted: _isTrusted,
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
        if (schedule == null)
          const SliverToBoxAdapter(
            child: NumerPending(child: NumerSkeleton(rows: 6)),
          )
        else
          ..._content(context, l10n, schedule),
      ],
    );
  }

  List<Widget> _content(
    BuildContext context,
    AppLocalizations l10n,
    RoomSchedule schedule,
  ) {
    final day = _day ?? _now.day;
    final term = schedule.termOn(day) ?? schedule.terms.firstOrNull;
    final blocks = term == null ? <String>[] : RoomSchedule.blocksOf(term);
    final known = [...blocks, libraryBlock];
    final block = known.contains(_block) ? _block! : known.first;
    final isLibrary = block == libraryBlock;
    final isExams = schedule.kindOf(day) == CampusDayKind.exams;
    return [
      SliverToBoxAdapter(
        child: TourMark(
          'rooms-content',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlockLine(blocks: blocks, selected: block, onSelect: _choose),
              if (isLibrary)
                LibraryRooms(open: widget.open)
              else ...[
                if (_day != null) _turner(schedule, day),
                if (!isExams)
                  ..._rooms(context, l10n, schedule, day, [
                    for (final room in term!.rooms)
                      if (room.block == block) room,
                  ]),
              ],
            ],
          ),
        ),
      ),
      if (isExams && !isLibrary)
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: NumerPending(child: RoomsPlain(l10n.roomsExams)),
          ),
        )
      else
        RoomsFoot(
          isLibrary ? l10n.roomsLibraryNote : _source(context, l10n, schedule),
        ),
    ];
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
    final isOff = schedule.kindOf(day) == CampusDayKind.off;
    // lessons of the term also name the days of a break inside it
    final shown = isOff ? rooms.map((room) => room.withoutLessons) : rooms;
    final tracked = shown.where((room) => room.isTracked).toList();
    final untracked = shown.where((room) => !room.isTracked);
    return [
      if (_day == null) ...[
        if (isOff)
          RoomHeading(_offTitle(context, l10n, schedule))
        else
          const SizedBox(height: NumerSpace.md),
        RoomsNow(
          rooms: tracked,
          day: day,
          minute: _now.minute,
          isDayOff: isOff,
          isTrusted: _isTrusted,
          onOpen: (room) => _open(room, day),
        ),
      ] else ...[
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
    ];
  }

  String _offTitle(
    BuildContext context,
    AppLocalizations l10n,
    RoomSchedule schedule,
  ) {
    final next = schedule.nextClassDay(_now.day);
    return next == null
        ? l10n.roomsNow
        : l10n.roomsNoClassesUntil(dayText(context, next));
  }

  String _source(
    BuildContext context,
    AppLocalizations l10n,
    RoomSchedule schedule,
  ) {
    final date = dayText(context, campusTime(schedule.checkedAt).day);
    return _isTrusted ? l10n.roomsSource(date) : l10n.roomsSourceOld(date);
  }
}
