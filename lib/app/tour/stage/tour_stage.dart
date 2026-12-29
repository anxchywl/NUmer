import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/rooms/rooms.dart';
import 'package:numer_app/features/schedule/schedule.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tour_mark.dart';
import 'package:numer_ui/numer_ui.dart';

import '../tour_stop.dart';
import 'sample_events.dart';
import 'sample_layout.dart';
import 'sample_market.dart';
import 'sample_piano.dart';
import 'sample_providers.dart';
import 'sample_state.dart';
import 'sample_timetable.dart';
import 'stage_input.dart';
import 'tour_direction.dart';

class TourStage extends StatefulWidget {
  const TourStage({
    super.key,
    required this.state,
    required this.modules,
    required this.hasGpa,
  });

  final TourState state;
  final List<ModuleDescriptor> modules;
  final bool hasGpa;

  @override
  State<TourStage> createState() => TourStageState();
}

class TourStageState extends State<TourStage> {
  final _surface = GlobalKey();
  final _navigator = GlobalKey<NavigatorState>();
  final _targets = TourTargets();
  final _now = DateTime.now();
  final _tab = ValueNotifier('home');
  late final input = StageInput(_surface);
  TransitionRoute<void>? _pushed;

  BuildContext? mark(String id) => _targets.target(id);
  Rect? bounds(BuildContext? context) => input.boundsOf(context);
  Iterable<BuildContext> find(bool Function(Widget) matches) =>
      input.find(matches);

  // what the tab bar leaves free, whatever lies over it has the whole phone
  Rect? get viewport {
    final whole = bounds(_surface.currentContext);
    if (whole == null) return null;
    final isCovered = _navigator.currentState?.canPop() ?? false;
    final bar = isCovered ? 0.0 : NumerTabBar.topOf(context);
    return Rect.fromLTRB(
      whole.left,
      whole.top,
      whole.right,
      whole.bottom - bar,
    );
  }

  Future<void> showBase(String tab) async {
    Route<void>? top;
    _navigator.currentState?.popUntil((one) {
      top ??= one;
      return true;
    });
    final route = _pushed ?? top;
    _pushed = null;
    if (route is TransitionRoute<void> && !route.isFirst) {
      NumerFeedback.silently(
        () => _navigator.currentState?.popUntil((one) => one.isFirst),
      );
      await route.completed;
    }
    if (!mounted) return;
    widget.state.restoreAccent();
    _tab.value = tab;
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> showDoor(TourStop stop) async {
    if (!mounted) return;
    final words = AppLocalizations.of(context)!;
    final clock = switch (stop) {
      TourStop.schedule => await TourTimetable.clock(_now),
      TourStop.rooms => await TourRooms.clock(_now),
      _ => _now,
    };
    if (!mounted) return;
    final page = switch (stop) {
      TourStop.events => sampleEvents(words, _now),
      TourStop.muto => sampleMarket(words, _now),
      TourStop.clavis => samplePiano(words.tourStudent, _now),
      TourStop.rooms => RoomsScreen(
        source: TourRooms(clock),
        prefs: () async => TourPreferences(),
        now: () => clock,
        open: (_) async => false,
      ),
      TourStop.settings => const SettingsScreen(),
      TourStop.schedule => ScheduleScreen(
        source: TourTimetable(clock),
        openPlans: TourClassPlans.new,
        now: () => clock,
      ),
      _ => throw StateError('a tab is not a pushed screen'),
    };
    final route = MaterialPageRoute<void>(builder: (_) => page);
    _pushed = route;
    _navigator.currentState?.push(route);
    await WidgetsBinding.instance.endOfFrame;
  }

  // waits until what the tour shows next has come to rest
  Future<TourCue> settled(TourStop stop, int beat) async {
    var cue = tourCue(this, stop, beat);
    Rect? last;
    var still = 0;
    for (var frame = 0; frame < 90 && still < 3; frame++) {
      if (cue.target?.mounted != true) cue = tourCue(this, stop, beat);
      final now = bounds(cue.target);
      final rests =
          now != null &&
          last != null &&
          (now.topLeft - last.topLeft).distance < 0.5 &&
          (now.bottomRight - last.bottomRight).distance < 0.5;
      still = rests ? still + 1 : 0;
      last = now;
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return cue;
    }
    return cue;
  }

  Rect? shown(BuildContext? target) {
    final rect = bounds(target)?.inflate(5);
    final area = viewport?.deflate(3);
    if (rect == null || area == null) return null;
    final part = rect.intersect(area);
    return part.isEmpty ? null : part;
  }

  Future<Rect?> reveal(BuildContext? target, {bool scroll = false}) async {
    if (target == null || !target.mounted) return null;
    final area = viewport;
    if (area == null) return null;
    final before = bounds(target);
    final seen = before?.intersect(area).height ?? 0;
    final whole = math.min(before?.height ?? 1, area.height);
    if (scroll || before == null || seen < whole * 0.6) {
      await Scrollable.ensureVisible(
        target,
        alignment: 0.45,
        duration: NumerMotion.of(context, const Duration(milliseconds: 420)),
        curve: Curves.easeInOutCubic,
      );
      await WidgetsBinding.instance.endOfFrame;
    } else if (before.left < area.left || before.right > area.right) {
      final line = Scrollable.maybeOf(target, axis: Axis.horizontal);
      final box = target.findRenderObject();
      if (line != null && box != null) {
        await line.position.ensureVisible(box, alignment: 0.5);
        await WidgetsBinding.instance.endOfFrame;
      }
    }
    if (!target.mounted) return null;
    return shown(target);
  }

  Future<void> press(TourCue? cue, Rect? at) async {
    if (cue == null || !cue.press || at == null) return;
    final to = bounds(cue.carryTo);
    if (to == null) {
      input.tap(at.center);
    } else {
      await input.carry(at.center, to.center);
    }
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: IgnorePointer(
        child: RepaintBoundary(
          key: _surface,
          child: TourMarkScope(
            targets: _targets,
            child: TourProviders(
              state: widget.state,
              modules: widget.modules,
              hasGpa: widget.hasGpa,
              now: _now,
              child: MediaQuery(
                // the words of the tour keep the full size
                data: MediaQuery.of(context).copyWith(
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.2),
                ),
                child: Navigator(
                  key: _navigator,
                  requestFocus: false,
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => ValueListenableBuilder(
                      valueListenable: _tab,
                      builder: (context, id, _) => _root(context, id),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _root(BuildContext context, String id) {
    final tabs = tourTabs(context, widget.modules.isNotEmpty);
    final page = switch (id) {
      'home' => TourHome(
        child: HomeScreen(
          clock: () => _now,
          actions: HomeActions(
            openStudy: () {},
            openHabits: () {},
            openGroups: () {},
            openGpa: widget.hasGpa ? () {} : null,
            openableModules: {for (final module in widget.modules) module.id},
            openUpcoming: (_, _) => false,
          ),
        ),
      ),
      'habits' => HabitsScreen(now: () => _now),
      'study' => StudyScreen(modules: const [], onOpenModule: (_) {}),
      'groups' => const GroupsScreen(),
      _ => CampusScreen(
        modules: widget.modules,
        soon: announcedModules(widget.modules),
        onOpen: (_) {},
      ),
    };
    return Scaffold(
      extendBody: true,
      body: ClipRect(child: page),
      bottomNavigationBar: NumerTabBar(
        currentIndex: tabs.indexWhere((tab) => tab.id == id),
        onTap: (_) {},
        items: [
          for (final tab in tabs)
            NumerTabItem(
              label: tab.label,
              icon: tab.icon,
              selectedIcon: tab.selectedIcon,
            ),
        ],
      ),
    );
  }
}
