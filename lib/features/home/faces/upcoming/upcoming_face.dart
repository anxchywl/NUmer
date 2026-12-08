import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import '../home_face.dart';
import 'upcoming_face_data.dart';
import 'upcoming_face_view.dart';

const _events = 'events';
const _piano = 'clavis';

// what can put something on the tile, events lead when both are there
const upcomingModules = [_events, _piano];

class UpcomingFace extends StatefulWidget {
  const UpcomingFace({
    super.key,
    required this.size,
    required this.actions,
    this.now = DateTime.now,
  });

  final HomeWidgetSize size;
  final HomeActions actions;
  final DateTime Function() now;

  @override
  State<UpcomingFace> createState() => _UpcomingFaceState();
}

class _UpcomingFaceState extends State<UpcomingFace> with DayWatch {
  late UpcomingStore _store;
  late String _uid;
  late UpcomingFaceData _data;
  Timer? _refresh;

  @override
  DateTime Function() get clock => widget.now;

  // runs again when the store or the account tells about a change
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _store = context.watch<UpcomingStore>();
    _uid = context.watch<AuthController>().currentUser?.uid ?? '';
    _read();
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  @override
  void onNewDay() => setState(_read);

  @override
  void onResume() => setState(_read);

  void _read() {
    final now = clock();
    _data = UpcomingFaceData(items: _store.upcoming(_uid), now: now);
    _refresh?.cancel();
    final validFor = _data.validFor;
    if (validFor == null) return;
    // a moment later, so an item that has just started is gone
    _refresh = Timer(
      validFor + const Duration(milliseconds: 50),
      () => setState(_read),
    );
  }

  // the module needs no item to open, only to know that it is meant
  void _browse(String moduleId) => widget.actions.openUpcoming(
    context,
    UpcomingItem(
      id: '',
      moduleId: moduleId,
      kind: moduleId == _events
          ? UpcomingKind.eventReminder
          : UpcomingKind.pianoBooking,
      title: '',
      startsAt: clock(),
      route: '',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final openable = widget.actions.openableModules;
    final module = upcomingModules.where(openable.contains).firstOrNull;
    return UpcomingFaceView(
      data: UpcomingFaceData(
        items: _data.items,
        now: _data.now,
        openable: openable,
      ),
      size: widget.size,
      onOpen: (item) => widget.actions.openUpcoming(context, item),
      onBrowse: module == null ? null : () => _browse(module),
      browseLabel: module == _piano
          ? l10n.moduleClavisTitle
          : l10n.homeUpcomingBrowse,
    );
  }
}

class UpcomingFaceExample extends StatelessWidget {
  const UpcomingFaceExample({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: UpcomingFaceView(
      data: upcomingExample(AppLocalizations.of(context)!, DateTime.now()),
      size: size,
    ),
  );
}

UpcomingFaceData upcomingExample(AppLocalizations l10n, DateTime now) {
  // morning, so the first item is still ahead whatever the time is
  final today = now.startOfDay;
  UpcomingItem item(int day, int hour, {bool isEvent = false}) => UpcomingItem(
    id: '$day-$hour',
    moduleId: isEvent ? _events : _piano,
    kind: isEvent ? UpcomingKind.eventReminder : UpcomingKind.pianoBooking,
    title: isEvent ? l10n.homeExampleEvent : l10n.moduleClavisTitle,
    startsAt: _at(today.addDays(day), hour),
    route: '',
  );
  return UpcomingFaceData(
    now: _at(today, 9),
    items: [
      item(0, 18),
      item(1, 12, isEvent: true),
      item(1, 16),
      item(3, 17, isEvent: true),
      item(5, 11),
    ],
  );
}

DateTime _at(DateTime day, int hour) =>
    DateTime(day.year, day.month, day.day, hour);
