import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/launch/entrance.dart';
import 'package:numer_app/shared/widgets/tab_swipe_lock.dart';

import '../grid/home_layout_store.dart';
import '../home_anchors.dart';
import 'home_tour.dart';
import 'home_tour_gate.dart';
import 'home_tour_layer.dart';

const _beforeTour = Duration(milliseconds: 250);

// decides once whether this visit to home shows the tour, and lets the prompts in after it
mixin HomeTourRunner<T extends StatefulWidget> on State<T> {
  late final HomeTour tour = HomeTour(anchors, onEnd: _onEnd, onGone: _onGone);
  final _ownGate = HomeTourGate();
  HomeTourGate? _shellGate;
  TabSwipeLock? _swipeLock;
  EntrancePhase? _phase;
  Timer? _wait;
  OverlayEntry? _entry;
  String _uid = '';
  bool _isDecided = false;
  bool _isAdding = false;

  HomeAnchors get anchors;

  // no other tab is there or on its way
  bool get isTabInFront;

  // completes when the add sheet is closed again
  Future<void> openGallery();

  HomeTourGate get _gate => _shellGate ?? _ownGate;
  HomeLayoutStore get _store => context.read<HomeLayoutStore>();

  // prompts of home itself wait too
  bool get isTourSettled => _gate.isOpen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shellGate ??= context.read<HomeTourGate?>();
    _swipeLock = TabSwipeLock.maybeOf(context);
    final entrance = EntranceScope.maybeOf(context);
    final next = entrance?.value ?? const Entrance(EntrancePhase.done);
    if (_isDecided || next.phase == _phase) return;
    _phase = next.phase;
    _uid = context.read<AuthController>().currentUser?.uid ?? '';
    if (next.phase != EntrancePhase.done) {
      // written before the picture ends, closing the app during it loses nothing
      if (next.firstRun) unawaited(_store.planTour(_uid));
      return;
    }
    _isDecided = true;
    if (entrance?.takeFirstRun() ?? false) unawaited(_store.planTour(_uid));
    if (!_store.isTourDue(_uid)) return _gate.open();
    _wait = Timer(_beforeTour, _startTour);
  }

  @override
  void dispose() {
    _wait?.cancel();
    anchors.controller.removeListener(_settle);
    _removeLayer();
    tour.dispose();
    _gate.open();
    super.dispose();
  }

  // runs inside a build, where nobody may be notified
  void followTourAccount(String uid) {
    if (uid == _uid || !_isDecided) return;
    _uid = uid;
    if (_wait?.isActive != true && !tour.isRunning) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_wait?.isActive ?? false) {
        _wait?.cancel();
        _settleWhenCalm();
      }
      tour.interrupt();
    });
  }

  bool _isInFront() =>
      mounted && isTabInFront && (ModalRoute.of(context)?.isCurrent ?? true);

  void _startTour() {
    if (!mounted) return;
    // it stays planned, so a busy start only puts it off until the next one
    final canShow =
        _isInFront() &&
        tour.canStart &&
        !context.read<AppState>().hasAnyActiveSession;
    if (!canShow) return _settleWhenCalm();
    _swipeLock?.hold(tour);
    tour.start();
    final overlay = Overlay.of(context, rootOverlay: true);
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    _entry = OverlayEntry(
      builder: (_) => themes.wrap(
        HomeTourLayer(tour: tour, isInFront: _isInFront, onAdd: addFromTour),
      ),
    );
    overlay.insert(_entry!);
    setState(() {});
  }

  // the plus of home, which also ends the tour
  Future<void> addFromTour() async {
    tour.finish();
    _isAdding = true;
    await openGallery();
    _isAdding = false;
    if (mounted) _settle();
  }

  void _onEnd(HomeTourEnd how) {
    _swipeLock?.release(tour);
    if (how == HomeTourEnd.interrupted) return;
    unawaited(_store.finishTour(_uid));
    if (how != HomeTourEnd.skipped) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      AppLocalizations.of(context)!.homeTourClosed,
      Directionality.of(context),
    );
  }

  void _onGone() {
    _removeLayer();
    if (!mounted) return;
    setState(() {});
    if (!_gate.isOpen) _settleWhenCalm();
  }

  void _removeLayer() {
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
  }

  void _settleWhenCalm() {
    anchors.controller.addListener(_settle);
    _settle();
  }

  // a prompt must not land on the add sheet or on a widget in the hand
  void _settle() {
    if (_gate.isOpen || tour.isRunning) return;
    if (_isAdding || anchors.controller.isEditing) return;
    anchors.controller.removeListener(_settle);
    setState(_gate.open);
  }
}
