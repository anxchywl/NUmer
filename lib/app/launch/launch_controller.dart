import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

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

const _reducedFade = 0.2;
const _veilIn = 0.25;
const _warmAt = 0.62;
const _parting = 0.73;
const _firstRunParting = 1.15;

// a plain page longer than this shows the message under it
const _reducedWait = 1.0;

// one clock above every page of the launch, from the first frame to home
class LaunchController extends ChangeNotifier {
  LaunchController({
    required bool reduceMotion,
    required this.scheme,
    this.onAccent,
    this.onReady,
    double expectedWait = homeAt,
  }) : _reduced = reduceMotion,
       _timeline = LaunchTimeline(firstRun: false, expectedWait: expectedWait);

  final entrance = EntranceController(const Entrance(EntrancePhase.waiting));

  // the account's accent, for the next launch to draw with before it is read
  final ValueChanged<Color>? onAccent;

  // how long the first page took, for the pace of the next launch
  final ValueChanged<double>? onReady;

  // a guess from the last launch until a page of the app itself is up
  ColorScheme scheme;
  bool _reduced;
  LaunchTimeline _timeline;
  LaunchView _view = LaunchView.loading;
  bool _wasReady = false;
  double _age = 0;
  double _leaving = 0;

  Completer<void> _finished = Completer<void>();

  final stage = ValueNotifier(LaunchStage.covered);
  double veil = 1;

  bool get isReduced => _reduced;
  bool get isFirstRun => _timeline.firstRun;
  double get t => _timeline.t;
  double get breath => _timeline.breath;
  double get drainTime => _reduced ? 0 : _leaving;
  bool get _isReady => _view != LaunchView.loading;
  bool get isOver => stage.value == LaunchStage.over;
  bool get _isLeaving => stage.value == LaunchStage.leaving;

  void show(LaunchView view) {
    if (isOver || _isLeaving) return;
    _view = view;
    if (_wasReady || !_isReady) return;
    _wasReady = true;
    if (!isFirstRun) onReady?.call(_age);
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
    entrance.value = Entrance(
      EntrancePhase.waiting,
      firstRun: true,
      reduced: reduceMotion,
    );
    stage.value = LaunchStage.closing;
    notifyListeners();
  }

  void tick(double seconds) {
    if (isOver) return;
    _age += seconds;
    if (_isLeaving) {
      _leave(seconds);
    } else if (_reduced) {
      _tickReduced();
    } else {
      _tickTide(seconds);
    }
    notifyListeners();
  }

  void _cover() {
    if (isFirstRun) veil = min(1, _age / _veilIn);
    if (veil < 1) return;
    // the page paints a little early, so its first paint is not on the reveal
    final warms = !_reduced && t >= _warmAt && _isReady;
    stage.value = warms ? LaunchStage.warming : LaunchStage.covered;
  }

  void _tickReduced() {
    _cover();
    if (veil < 1) return;
    if (_isReady || _age > _reducedWait) _startLeaving();
  }

  void _tickTide(double seconds) {
    _timeline.tick(seconds, isReady: _isReady);
    _cover();
    if (_timeline.settled && _isReady) _startLeaving();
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
    if (plays && !_reduced && entrance.hasPieces) veil = 0;
  }

  void _leave(double seconds) {
    _leaving += seconds;
    if (_reduced) {
      final left = 1 - _leaving / _reducedFade;
      veil = min(veil, max(0, left));
      if (left <= 0) _finish();
      return;
    }
    final passed = _leaving / (isFirstRun ? _firstRunParting : _parting);
    final left = 1 - Curves.easeInOut.transform(min(1, passed));
    veil = min(veil, left);
    if (passed >= 1) _finish();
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
