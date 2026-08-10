import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../../grid/home_widget.dart';
import 'group_face_data.dart';
import 'group_face_view.dart';
import 'group_watch.dart';

class GroupFace extends StatefulWidget {
  const GroupFace({
    super.key,
    required this.size,
    required this.onOpen,
    this.clock = DateTime.now,
  });

  final HomeWidgetSize size;
  final VoidCallback onOpen;
  final DateTime Function() clock;

  @override
  State<GroupFace> createState() => _GroupFaceState();
}

class _GroupFaceState extends State<GroupFace>
    with WidgetsBindingObserver, DayWatch {
  GroupWatch? _watch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  DateTime Function() get clock => widget.clock;

  @override
  void onNewDay() => _watch?.onNewDay();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.watch<AuthController>().currentUser?.uid ?? '';
    if (_watch?.uid == uid) return;
    _watch?.dispose();
    _watch =
        GroupWatch(
            context.read<GroupService>(),
            uid,
            study: context.read<AppState>(),
            now: clock,
          )
          ..watchesNudges = widget.size == HomeWidgetSize.large
          ..start();
  }

  @override
  void didUpdateWidget(GroupFace oldWidget) {
    super.didUpdateWidget(oldWidget);
    _watch!.watchesNudges = widget.size == HomeWidgetSize.large;
  }

  // nothing listens to firestore while the app is in the background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _watch?.start();
      case AppLifecycleState.paused || AppLifecycleState.detached:
        _watch?.stop();
      case AppLifecycleState.inactive || AppLifecycleState.hidden:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _watch?.dispose();
    super.dispose();
  }

  Future<void> _nudge() async {
    final l10n = AppLocalizations.of(context)!;
    final watch = _watch!;
    final wait = watch.nudgeWait;
    if (wait != null) {
      showAppMessage(
        context,
        wait.inMinutes > 0
            ? l10n.nudgeWaitMinutes(wait.inMinutes)
            : l10n.nudgeWaitSeconds(wait.inSeconds),
      );
      return;
    }
    final message = (await watch.nudge()).message(l10n);
    if (message == null || !mounted) return;
    showAppMessage(context, message, isError: true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _watch!,
    builder: (context, _) => GroupFaceView(
      size: widget.size,
      data: _watch!.data,
      onOpen: widget.onOpen,
      nudged: _watch!.nudgeWait != null,
      onNudge: _nudge,
    ),
  );
}

class GroupFaceExample extends StatelessWidget {
  const GroupFaceExample({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => GroupFaceView(
    size: size,
    data: groupExample(AppLocalizations.of(context)!),
  );
}

GroupFaceData groupExample(AppLocalizations l10n) {
  final [first, third, fourth, fifth] = l10n.homeExampleNames.split(',');
  GroupMate mate(int rank, String name, int minutes) => GroupMate(
    id: '$rank',
    name: name,
    rank: rank,
    seconds: minutes * 60,
    isYou: rank == 2,
    acceptsNudges: true,
    quietDays: minutes == 0 ? 3 : null,
  );
  return GroupFaceData(
    status: GroupFaceStatus.ready,
    name: l10n.homeExampleGroup,
    mates: [
      mate(1, first, 490),
      mate(2, '', 400),
      mate(3, third, 305),
      mate(4, fourth, 200),
      mate(5, fifth, 0),
    ],
  );
}
