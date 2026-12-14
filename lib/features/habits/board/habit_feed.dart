import 'dart:async';

import 'package:numer_app/core/data/sync/sync_service.dart';

import '../data/habit_service.dart';
import '../models/habit.dart';

// live and archived habits of one account, told together
class HabitFeed {
  HabitFeed(this._service, this._sync, this._onHabits) {
    _sync.addAfterPullListener(_reload);
  }

  final HabitService _service;
  final SyncService _sync;
  final void Function(List<Habit> live, List<Habit> archived) _onHabits;

  String _uid = '';
  StreamSubscription<List<Habit>>? _liveWatch;
  StreamSubscription<List<Habit>>? _archivedWatch;
  List<Habit>? _live;
  List<Habit>? _archived;
  Timer? _telling;

  void follow(String uid) {
    if (uid == _uid) return;
    _uid = uid;
    _live = _archived = null;
    _listen();
  }

  void _listen() {
    _stop();
    if (_uid.isEmpty) return;
    _liveWatch = _service.habitsStream(_uid).listen((habits) {
      _live = habits;
      _tell();
    });
    _archivedWatch = _service.archivedHabitsStream(_uid).listen((habits) {
      _archived = habits;
      _tell();
    });
  }

  // a habit that changes sides leaves one list a moment before it joins the other
  void _tell() {
    _telling ??= Timer(Duration.zero, () {
      _telling = null;
      final (live, archived) = (_live, _archived);
      if (live != null && archived != null) _onHabits(live, archived);
    });
  }

  // a pull writes habits to hive without telling an open stream
  Future<void> _reload() async => _listen();

  void _stop() {
    _telling?.cancel();
    _telling = null;
    _liveWatch?.cancel();
    _archivedWatch?.cancel();
  }

  void dispose() {
    _sync.removeAfterPullListener(_reload);
    _stop();
  }
}
