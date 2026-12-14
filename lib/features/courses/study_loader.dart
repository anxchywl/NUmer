import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';

// keeps figures read from storage current, one read for many changes at once
mixin StudyLoader<W extends StatefulWidget, D> on State<W> {
  // null until the first read is done
  D? study;

  // start every storage read before the first await, the account may close after it
  Future<D> loadStudy(AppState state);

  late final StreamSubscription<void> _sessions;
  bool _isScheduled = false;
  int _loads = 0;

  @override
  void initState() {
    super.initState();
    _sessions = Storage.sessionUpdates.listen((_) => refreshStudy());
  }

  // the state speaks up after a sync, a new day, a note and every course change
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.watch<AppState>();
    refreshStudy();
  }

  @override
  void dispose() {
    _sessions.cancel();
    super.dispose();
  }

  void refreshStudy() {
    if (_isScheduled) return;
    _isScheduled = true;
    scheduleMicrotask(() {
      _isScheduled = false;
      unawaited(_load());
    });
  }

  Future<void> _load() async {
    // a pushed screen outlives the account by a moment when it is signed out
    if (!mounted || LocalDatabase.instance.currentUid == null) return;
    final load = ++_loads;
    final next = await loadStudy(context.read<AppState>());
    if (!mounted || load != _loads || next == study) return;
    setState(() => study = next);
  }
}
