import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import 'course_page.dart';
import 'gpa_page.dart';
import 'study_grades.dart';
import 'study_overview.dart';
import 'study_tiles.dart';

const _sidePadding = 18.0;
const _tileGap = 14.0;

class StudyScreen extends StatefulWidget {
  const StudyScreen({
    super.key,
    required this.modules,
    required this.onOpenModule,
  });

  final List<ModuleDescriptor> modules;
  final void Function(ModuleDescriptor) onOpenModule;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen>
    with StudyLoader<StudyScreen, StudyOverview> {
  StreamSubscription<void>? _habits;

  @override
  Future<StudyOverview> loadStudy(AppState state) {
    // the state is silent about habits, the box closes with its account
    _habits ??= LocalDatabase.instance.habitChanges().listen(
      (_) => refreshStudy(),
      onDone: () => _habits = null,
    );
    return loadStudyOverview(state, DateTime.now());
  }

  @override
  void dispose() {
    _habits?.cancel();
    super.dispose();
  }

  void _open(Widget screen) => Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  void _openStats() => _open(const StatsScreen(onOpenCourse: openCoursePage));

  // false until the sessions are read, so the row never flashes
  bool get _hasNoSessions => study?.latest.list.isEmpty ?? false;

  void _openGpa(ModuleDescriptor gpa) =>
      openGpaPage(context, onEditSemesters: (_) => widget.onOpenModule(gpa));

  bool _hasGrades(GradesOverview? grades) =>
      grades?.semesters.any((semester) => semester.courses.isNotEmpty) ?? false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context)!;
    final gpa = widget.modules
        .where((module) => module.id == gradusModule.id)
        .firstOrNull;
    final hasCourses = state.courses.isNotEmpty;
    final grades = StudyGrades.watch(
      context,
      state.courses,
      isVisible: gpa != null,
    );
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          ShellHeader(
            title: Text(l10n.navStudy),
            actions: [
              NumerIconAction(
                icon: const Icon(Icons.add),
                tooltip: l10n.addCourse,
                onPressed: () => showAddCourseSheet(context),
              ),
            ],
          ),
          const SliverToBoxAdapter(
            child: ActiveSessionBar(
              onOpen: openCoursePage,
              sideInset: _sidePadding,
            ),
          ),
          if (hasCourses) ...[
            SliverToBoxAdapter(child: _tiles(grades.overview, gpa)),
            CourseListSliver(
              hidden: grades.earlier,
              letterOf: grades.letterOf,
              onOpenCourse: (course) => openCoursePage(context, course),
            ),
            SliverToBoxAdapter(child: _history(state.courses)),
          ],
          SliverToBoxAdapter(
            child: _modules(
              hasCourses: hasCourses,
              gpa: hasCourses && !_hasGrades(grades.overview) ? gpa : null,
            ),
          ),
          // an account that is still loading has no courses either
          if (!hasCourses && state.isHydrated)
            SliverFillRemaining(
              hasScrollBody: false,
              child: study == null ? null : _noCourses(study!),
            )
          else
            SliverPadding(
              padding: EdgeInsets.only(bottom: tabBarClearance(context)),
            ),
        ],
      ),
    );
  }

  Widget _tiles(GradesOverview? grades, ModuleDescriptor? gpa) {
    final study = this.study;
    final tiles = [
      if (grades != null && _hasGrades(grades) && gpa != null)
        GpaTile(overview: grades, onTap: () => _openGpa(gpa)),
      if (study != null && study.latest.list.isNotEmpty)
        WeekTile(week: study.week, now: DateTime.now(), onTap: _openStats),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        _sidePadding,
        NumerSpace.md,
        _sidePadding,
        20,
      ),
      child: Row(
        spacing: _tileGap,
        children: [for (final tile in tiles) Expanded(child: tile)],
      ),
    );
  }

  Widget _history(List<Course> courses) {
    final l10n = AppLocalizations.of(context)!;
    final latest = study?.latest.list;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_sidePadding, 24, _sidePadding, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.history, style: context.text.heading),
                ),
              ),
              NumerPressable(
                onTap: () => _open(const HistoryScreen()),
                child: SizedBox(
                  height: 48,
                  child: Center(
                    child: Text(
                      l10n.studySeeAll,
                      style: context.text.itemStrong.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (latest != null && latest.isEmpty)
            Text(
              l10n.studyNoSessions,
              style: context.text.item.copyWith(
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          for (final session in latest ?? const <StudySession>[])
            _session(l10n, session, courses),
        ],
      ),
    );
  }

  Widget _session(
    AppLocalizations l10n,
    StudySession session,
    List<Course> courses,
  ) {
    final course = courses.where((c) => c.id == session.courseId).firstOrNull;
    return SessionRow(
      key: ValueKey(session.id),
      color: course?.color ?? Theme.of(context).colorScheme.outline,
      title: course?.name ?? l10n.courseFallback,
      details: [
        dayName(l10n, session.day),
        clockTime(l10n, session.start),
        session.note,
      ],
      seconds: session.seconds,
      onTap: course == null ? null : () => openCoursePage(context, course),
    );
  }

  // what has no figure for a tile yet stays reachable as a row
  Widget _modules({required bool hasCourses, required ModuleDescriptor? gpa}) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      // the row brings its own inset, which is a little smaller
      padding: const EdgeInsets.symmetric(
        horizontal: _sidePadding - NumerSpace.lg,
      ),
      child: Column(
        children: [
          if (hasCourses && _hasNoSessions)
            NumerRow(
              title: l10n.statistics,
              showChevron: true,
              onTap: _openStats,
            ),
          for (final module in widget.modules)
            if (module.id != gradusModule.id || module == gpa)
              NumerRow(
                title: module.title(l10n),
                subtitle: module.subtitle(l10n),
                showChevron: true,
                onTap: () => module == gpa
                    ? _openGpa(module)
                    : widget.onOpenModule(module),
              ),
        ],
      ),
    );
  }

  Widget _noCourses(StudyOverview study) {
    final l10n = AppLocalizations.of(context)!;
    final quiet = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _sidePadding,
        0,
        _sidePadding,
        tabBarClearance(context),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l10n.noCoursesYet,
            textAlign: TextAlign.center,
            style: context.text.heading.copyWith(color: quiet),
          ),
          // habits and older sessions have their figures there
          if (study.hasHabits || study.latest.list.isNotEmpty)
            NumerPressable(
              onTap: _openStats,
              semanticLabel: l10n.statistics,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.statistics,
                      style: context.text.item.copyWith(color: quiet),
                    ),
                    Icon(Icons.chevron_right, size: 20, color: quiet),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
