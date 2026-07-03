import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/launch/launch_timeline.dart';
import 'package:numer_app/shared/launch/entrance.dart';

enum LaunchView { loading, home, screen }

enum LaunchStage {
  closing,
  covered,
  warming,
  leaving,
  over;

  // nothing under the picture can be seen or touched
  bool get hidesPage => this == covered || this == warming;
}

const _screenFade = 0.24;
const _reducedFade = 0.2;
const _veilIn = 0.25;
const _warmAt = 5.2;
const _quickHomeFade = 0.32;
const _firstRunHomeFade = 0.75;

// a plain page longer than this shows the message under it
const _reducedWait = 1.0;

// one clock above every page of the launch, from the first frame to home
class LaunchController extends ChangeNotifier {
  LaunchController({
    required bool reduceMotion,
    required this.scheme,
    this.onAccent,
  }) : _reduced = reduceMotion;

  final entrance = EntranceController(const Entrance(EntrancePhase.waiting));

  // the account's accent, for the next launch to draw with before it is read
  final ValueChanged<Color>? onAccent;

  // a guess from the last launch until a page of the app itself is up
  ColorScheme scheme;
  bool _reduced;
  LaunchTimeline _timeline = LaunchTimeline(firstRun: false);
  LaunchView _view = LaunchView.loading;
  double _age = 0;
  double _leaving = 0;

  Completer<void> _finished = Completer<void>();

  final stage = ValueNotifier(LaunchStage.covered);
  double veil = 1;
  double light = 1;

  bool get isReduced => _reduced;
  bool get isFirstRun => _timeline.firstRun;
  double get t => _timeline.t;
  double get turned => _timeline.turned;
  bool get isOver => stage.value == LaunchStage.over;
  bool get _isLeaving => stage.value == LaunchStage.leaving;

  void show(LaunchView view) {
    if (!isOver && !_isLeaving) _view = view;
  }

  Future<void> get finished => isOver ? Future.value() : _finished.future;

  void startFirstRun({required bool reduceMotion}) {
    _reduced = reduceMotion;
    _timeline = LaunchTimeline(firstRun: true);
    _view = LaunchView.loading;
    if (isOver) _finished = Completer<void>();
    _age = 0;
    _leaving = 0;
    veil = 0;
    light = 1;
    entrance.value = Entrance(
      EntrancePhase.waiting,
      firstRun: true,
      reduced: reduceMotion,
    );
    stage.value = LaunchStage.closing;
    notifyListeners();
  }

  void skip() => _timeline.skip();

  void tick(double seconds) {
    if (isOver) return;
    _age += seconds;
    if (_isLeaving) {
      _leave(seconds);
    } else if (_reduced) {
      _tickReduced();
    } else {
      _tickSky(seconds);
    }
    notifyListeners();
  }

  void _cover() {
    if (isFirstRun) veil = min(1, _age / _veilIn);
    if (veil < 1) return;
    // home paints a little early, so its first paint is not on the reveal
    final warms = !_reduced && t >= _warmAt;
    stage.value = warms ? LaunchStage.warming : LaunchStage.covered;
  }

  void _tickReduced() {
    _cover();
    if (veil < 1) return;
    if (_view != LaunchView.loading || _age > _reducedWait) _startLeaving();
  }

  void _tickSky(double seconds) {
    if (_view == LaunchView.screen) return _startLeaving();
    _timeline.tick(seconds, ready: _view == LaunchView.home);
    _cover();
    if (_timeline.revealsHome) _startLeaving();
  }

  void _startLeaving() {
    stage.value = LaunchStage.leaving;
    // the message under a slow plain page is no entrance yet
    final plays = _view == LaunchView.home;
    entrance.value = Entrance(
      plays ? EntrancePhase.playing : EntrancePhase.done,
      firstRun: isFirstRun && plays,
      reduced: _reduced,
    );
    // pieces that reveal themselves need no second fade above them
    if (plays && entrance.hasPieces) veil = 0;
  }

  void _leave(double seconds) {
    _leaving += seconds;
    if (_view != LaunchView.home || _reduced) {
      final left = 1 - _leaving / (_reduced ? _reducedFade : _screenFade);
      veil = min(veil, max(0, left));
      light = max(0, left);
      if (left <= 0) _finish();
      return;
    }
    _timeline.tick(seconds, ready: true);
    final time = isFirstRun ? _firstRunHomeFade : _quickHomeFade;
    final shown = NumerMotion.enter.transform(min(1, _leaving / time));
    veil = min(veil, 1 - shown);
    if (_timeline.ended) _finish();
  }

  void _finish() {
    stage.value = LaunchStage.over;
    veil = 0;
    entrance.value = Entrance(
      EntrancePhase.done,
      firstRun: entrance.value.firstRun,
      reduced: _reduced,
    );
    _finished.complete();
  }

  @override
  void dispose() {
    stage.dispose();
    entrance.dispose();
    super.dispose();
  }
}
