import 'dart:math' as math;

import 'package:flutter/material.dart';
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

import '../tour_guide.dart';
import '../tour_stop.dart';
import 'sample_events.dart';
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

  double _covered = 0;
  late MediaQueryData _phone;

  Rect? get viewport {
    final whole = bounds(_surface.currentContext);
    if (whole == null) return null;
    return Rect.fromLTRB(
      whole.left,
      whole.top,
      whole.right,
      whole.bottom - _covered,
    );
  }

  Future<void> showBase(String tab) async {
    final route = _pushed;
    if (route != null) {
      _pushed = null;
      NumerFeedback.silently(
        () => _navigator.currentState?.popUntil((one) => one.isFirst),
      );
      await route.completed;
    }
    if (!mounted) return;
    _tab.value = tab;
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> showDoor(TourStop stop) async {
    if (!mounted) return;
    final words = AppLocalizations.of(context)!;
    final clock = stop == TourStop.schedule || stop == TourStop.rooms
        ? await TourTimetable.clock(_now)
        : _now;
    if (!mounted) return;
    final page = switch (stop) {
      TourStop.events => sampleEvents(words, _now),
      TourStop.muto => sampleMarket(words, _now),
      TourStop.clavis => samplePiano(words.tourStudent, _now),
      TourStop.rooms => RoomsScreen(
        source: TourRooms(clock),
        now: () => clock,
        open: (_) async => false,
        initialBlock: '7',
        rememberBlock: false,
      ),
      TourStop.schedule => ScheduleScreen(
        source: TourTimetable(clock),
        openPlans: TourClassPlans.new,
        now: () => clock,
      ),
      TourStop.settings => const SettingsScreen(),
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

  bool tap(Rect? target) => target != null && input.tap(target.center);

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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final media = MediaQuery.of(context);
                  _phone = media;
                  _covered = constraints is TourStageConstraints
                      ? constraints.covered
                      : 0;
                  final inset = math.max(_covered, media.padding.bottom);
                  return MediaQuery(
                    data: media.copyWith(
                      size: constraints.biggest,
                      padding: media.padding.copyWith(bottom: inset),
                      viewPadding: media.viewPadding.copyWith(bottom: inset),
                      // the words of the tour below keep the full size
                      textScaler: media.textScaler.clamp(maxScaleFactor: 1.2),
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
                  );
                },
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
      'home' => HomeScreen(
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
      'habits' => HabitsScreen(now: () => _now),
      'study' => StudyScreen(modules: const [], onOpenModule: (_) {}),
      'groups' => const GroupsScreen(),
      _ => CampusScreen(modules: widget.modules, onOpen: (_) {}),
    };
    return Scaffold(
      extendBody: true,
      body: ClipRect(child: page),
      // the bar stands where it does in the app, only the page makes room
      bottomNavigationBar: MediaQuery(
        data: _phone,
        child: NumerTabBar(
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
      ),
    );
  }
}
