import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/navigation/tour_replay.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/shared/launch/entrance.dart';
import 'package:provider/provider.dart';

import '../modules/module_registry.dart';
import '../tour/tour_layer.dart';
import 'app_shell.dart';
import 'shell_hooks.dart';

mixin ShellTour on State<AppShell>, ShellHooks {
  String? _tourOwner;
  Timer? _tourWait;
  bool _tourDecided = false;
  bool _tourInterrupted = false;
  bool _didShowTour = false;
  bool _showTour = false;

  bool get canShowStreak => tourGate.isOpen && !_didShowTour;

  bool get canStartTour;

  void showHome();

  @override
  void initState() {
    super.initState();
    TourReplay.instance.addListener(_replay);
  }

  void _replay() {
    if (_showTour || !_tourDecided) return;
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route.isFirst);
    showHome();
    setState(() => _showTour = _didShowTour = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final entrance = EntranceScope.maybeOf(context);
    final phase = entrance?.value ?? const Entrance(EntrancePhase.done);
    final uid = context.watch<AuthController>().currentUser?.uid;
    if (uid != _tourOwner && _tourDecided) {
      interruptTour();
      return;
    }
    if (_tourDecided) return;
    _tourOwner = uid;
    final store = context.read<HomeLayoutStore?>();
    if (uid != null &&
        store != null &&
        phase.firstRun &&
        !store.isTourDone(uid)) {
      unawaited(store.planTour(uid));
    }
    if (phase.phase != EntrancePhase.done) return;
    if (uid != null &&
        store != null &&
        (entrance?.takeFirstRun() ?? false) &&
        !store.isTourDone(uid)) {
      unawaited(store.planTour(uid));
    }
    _tourDecided = true;
    _tourWait = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      final ready =
          !_tourInterrupted &&
          canStartTour &&
          uid != null &&
          store?.isTourDue(uid) == true &&
          !context.read<AppState>().hasAnyActiveSession &&
          (ModalRoute.isCurrentOf(context) ?? true);
      if (ready) {
        setState(() => _showTour = _didShowTour = true);
      } else {
        setState(tourGate.open);
      }
    });
  }

  void interruptTour() {
    _tourInterrupted = true;
    if (!_showTour) return;
    setState(() => _showTour = false);
    tourGate.open();
  }

  void _finishTour() {
    final uid = _tourOwner;
    if (uid != null) unawaited(context.read<HomeLayoutStore>().finishTour(uid));
    setState(() => _showTour = false);
    tourGate.open();
  }

  Widget withTour(Widget child) {
    final config = context.watch<AppConfigService>();
    final uid = _tourOwner ?? '';
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          excluding: _showTour,
          child: ExcludeFocus(excluding: _showTour, child: child),
        ),
        if (_showTour)
          TourLayer(
            accent: context.watch<AppState>().accentColor,
            own: context.read<AppState>(),
            modules: visibleModules(
              ModuleSection.campus,
              config,
              uid,
              registry: widget.registry,
            ),
            hasGpa: config.isModuleVisible(gpaFlag, uid),
            onFinished: _finishTour,
          ),
      ],
    );
  }

  @override
  void dispose() {
    _tourWait?.cancel();
    TourReplay.instance.removeListener(_replay);
    super.dispose();
  }
}
