import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tour_mark.dart';

import '../../grid/home_widget.dart';
import '../home_face.dart';
import '../home_face_frame.dart';
import 'week_face_data.dart';
import 'week_face_loader.dart';
import 'week_face_view.dart';

const _refreshEvery = Duration(minutes: 5);

class WeekFace extends StatefulWidget {
  const WeekFace({super.key, required this.size, required this.actions});

  final HomeWidgetSize size;
  final HomeActions actions;

  @override
  State<WeekFace> createState() => _WeekFaceState();
}

class _WeekFaceState extends State<WeekFace> with DayWatch {
  late final SyncService _sync;
  StreamSubscription<void>? _sessions;
  bool _isSample = false;
  WeekFaceData? _data;
  String? _loadedFor;

  // courses of another semester than the current one
  Set<String> _earlier = const {};
  int _loads = 0;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    _sync = context.read<SyncService>()..addAfterPullListener(_load);
    _keepCurrent();
  }

  void _follow(BuildContext context) {
    _isSample = TourMarkScope.maybeOf(context) != null;
    if (!_isSample) _sessions ??= Storage.sessionUpdates.listen((_) => _load());
    final state = context.watch<AppState>();
    final earlier = StudyGrades.watch(context, state.courses).earlier;
    if (!state.isHydrated) return;
    _earlier = earlier;
    // the state also tells about timers, which change nothing that is stored
    final version = [
      state.weekStart,
      state.todayTotalSeconds(),
      for (final course in state.courses) ...[
        course.id,
        course.name,
        earlier.contains(course.id),
      ],
    ].join('\n');
    if (version == _loadedFor) return;
    _loadedFor = version;
    _load();
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _sync.removeAfterPullListener(_load);
    _sessions?.cancel();
    super.dispose();
  }

  @override
  void onNewDay() => _load();

  @override
  void onResume() {
    _load();
    _keepCurrent();
  }

  // the moment last week is cut at moves with the clock
  void _keepCurrent() {
    _refresh?.cancel();
    _refresh = Timer.periodic(_refreshEvery, (_) => _load());
  }

  Future<void> _load() async {
    // home outlives the account by a moment when it is signed out
    if (!_isSample && LocalDatabase.instance.currentUid == null) return;
    final load = ++_loads;
    final data = await loadWeekFace(
      context.read<AppState>(),
      clock(),
      earlier: _earlier,
    );
    if (!mounted || load != _loads) return;
    setState(() => _data = data);
  }

  @override
  Widget build(BuildContext context) {
    _follow(context);
    final data = _data;
    if (data == null) {
      return HomeFaceFrame(
        size: widget.size,
        onTap: widget.actions.openStudy,
        semanticLabel: AppLocalizations.of(context)!.homeWeekTitle,
        child: const SizedBox.expand(),
      );
    }
    return WeekFaceView(
      data: data,
      size: widget.size,
      onOpen: widget.actions.openStudy,
    );
  }
}

class WeekFaceExample extends StatelessWidget {
  const WeekFaceExample({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: WeekFaceView(
      data: weekExample(AppLocalizations.of(context)!, DateTime.now()),
      size: size,
    ),
  );
}

// a full week that ends today, so the example has no empty days
WeekFaceData weekExample(AppLocalizations l10n, DateTime now) {
  const week = [80, 95, 0, 45, 160, 30, 60];
  const quiet = [70, 0, 50, 30, 140, 90, 0];
  return WeekFaceData(
    start: now.startOfDay.addDays(1 - weekFaceWeeks * 7),
    days: [
      for (var i = 1; i < weekFaceWeeks; i++)
        for (final (day, minutes) in quiet.indexed)
          (i * 3 + day * 5) % 4 == 0 ? 0 : (minutes + i * 7) % 170 * 60,
      for (final minutes in week) minutes * 60,
    ],
    today: weekFaceWeeks * 7 - 1,
    lastWeekSoFar: 390 * 60,
    topCourse: (name: l10n.homeExampleCourseA, seconds: 255 * 60),
  );
}
