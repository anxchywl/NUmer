import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import 'course_sheet.dart';
import 'gpa_page.dart';
import 'semester_chooser.dart';
import 'study_grades.dart';
import 'semester_study.dart';
import 'study_sections.dart';

const _sidePadding = 18.0;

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
    with
        StudyLoader<StudyScreen, StudySessions>,
        SingleTickerProviderStateMixin {
  // only looked at here, the current semester stays what it is
  String? _semesterId;
  String? _shownId;
  bool _isChoosing = false;
  final _header = GlobalKey();

  late final AnimationController _turn;
  late final CurvedAnimation _arrival;
  Animation<Offset> _slide = const AlwaysStoppedAnimation(Offset.zero);

  @override
  void initState() {
    super.initState();
    _turn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1,
    );
    _arrival = CurvedAnimation(parent: _turn, curve: NumerMotion.enter);
  }

  @override
  Future<StudySessions> loadStudy(AppState state) => loadSessions();

  @override
  void dispose() {
    _arrival.dispose();
    _turn.dispose();
    super.dispose();
  }

  void _open(Widget screen) => Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  void _openGpa(ModuleDescriptor gpa) =>
      openGpaPage(context, onEditSemesters: (_) => widget.onOpenModule(gpa));

  bool _hasGrades(GradesOverview? grades) =>
      grades?.semesters.any((semester) => semester.courses.isNotEmpty) ?? false;

  SemesterResult? _semester(GradesOverview? grades) =>
      grades?.semesters.where((s) => s.id == _semesterId).firstOrNull ??
      grades?.current;

  bool _isOver(GradesOverview? grades) =>
      _hasGrades(grades) && _semester(grades)?.id != grades?.current?.id;

  // one prepared early has nothing to show yet
  List<SemesterResult> _choices(GradesOverview grades) => [
    for (final semester in grades.semesters)
      if (semester.courses.isNotEmpty || semester.id == grades.current?.id)
        semester,
  ];

  SemesterStudy _studyOf(SemesterResult semester) => SemesterStudy.of(
    study ?? const StudySessions([]),
    {for (final course in semester.courses) course.id},
  );

  Future<void> _choose(
    List<SemesterResult> choices,
    SemesterResult semester,
  ) async {
    final header = _header.currentContext?.findRenderObject();
    final top = header is RenderSliver ? header.geometry?.paintExtent : null;
    if (_isChoosing || top == null) return;
    _shownId = semester.id;
    setState(() => _isChoosing = true);
    await showSemesterChooser(
      context,
      top: top,
      semesters: choices,
      chosen: semester.id,
      onPick: (id) => _show(id, choices),
    );
    if (mounted) setState(() => _isChoosing = false);
  }

  void _show(String id, List<SemesterResult> choices) {
    int place(String? id) => choices.indexWhere((s) => s.id == id);
    // the newest is first and stands on the right of the line
    final side = place(id) < place(_shownId) ? 1.0 : -1.0;
    setState(() {
      _semesterId = _shownId = id;
      _slide = _arrival.drive(
        Tween(begin: Offset(0.12 * side, 0), end: Offset.zero),
      );
    });
    if (!MediaQuery.disableAnimationsOf(context)) _turn.forward(from: 0);
  }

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
    final isOver = hasCourses && _isOver(grades.overview);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          ShellHeader(
            key: _header,
            title: _title(l10n, hasCourses ? grades.overview : null),
            actions: [
              NumerIconAction(
                icon: const Icon(Icons.history),
                tooltip: l10n.history,
                onPressed: () => _open(const HistoryScreen()),
              ),
              NumerIconAction(
                icon: const Icon(Icons.add),
                tooltip: l10n.addCourse,
                onPressed: () => showAddCourseSheet(context),
              ),
            ],
          ),
          const SliverToBoxAdapter(
            child: ActiveSessionBar(
              onOpen: openCourseSheet,
              sideInset: _sidePadding,
            ),
          ),
          if (hasCourses)
            SliverFadeTransition(
              opacity: _arrival,
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: SlideTransition(
                      position: _slide,
                      child: _top(grades.overview, gpa),
                    ),
                  ),
                  _courses(state.courses, grades, isOver: isOver),
                  SliverToBoxAdapter(
                    child: SlideTransition(
                      position: _slide,
                      child: _time(grades.overview),
                    ),
                  ),
                ],
              ),
            ),
          SliverToBoxAdapter(
            child: _modules(
              hasCourses && !_hasGrades(grades.overview) ? gpa : null,
            ),
          ),
          // an account that is still loading has no courses either
          if (!hasCourses && state.isHydrated)
            SliverFillRemaining(hasScrollBody: false, child: _noCourses())
          else
            SliverPadding(
              padding: EdgeInsets.only(bottom: tabBarClearance(context)),
            ),
        ],
      ),
    );
  }

  Widget _title(AppLocalizations l10n, GradesOverview? grades) {
    final semester = _semester(grades);
    if (semester == null || !_hasGrades(grades)) return Text(l10n.navStudy);
    final choices = _choices(grades!);
    return SemesterTitle(
      semester: semester,
      isOpen: _isChoosing,
      onTap: choices.length < 2 ? null : () => _choose(choices, semester),
    );
  }

  Widget _courses(
    List<Course> courses,
    StudyGrades grades, {
    required bool isOver,
  }) {
    final semester = isOver ? _semester(grades.overview) : null;
    final own = {...?semester?.courses.map((course) => course.id)};
    return CourseListSliver(
      hidden: semester == null
          ? grades.earlier
          : {
              for (final course in courses)
                if (!own.contains(course.id)) course.id,
            },
      totals: semester == null ? null : _studyOf(semester).byCourse,
      slide: _slide,
      letterOf: grades.letterOf,
      onOpenCourse: (course) => openCourseSheet(context, course),
    );
  }

  // where the time went, a running semester by any period
  Widget _time(GradesOverview? grades) {
    final past = _isOver(grades) ? _studyOf(_semester(grades)!) : null;
    final isEmpty = past == null
        ? study?.list.isEmpty ?? true
        : past.total == 0;
    if (isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(_sidePadding, 28, _sidePadding, 20),
      child: past == null
          ? const StudyStatistics(onOpenCourse: openCourseSheet)
          : SemesterTimeSection(study: past),
    );
  }

  Widget _top(GradesOverview? grades, ModuleDescriptor? gpa) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_hasGrades(grades) && gpa != null)
          GpaSection(semester: _semester(grades), onTap: () => _openGpa(gpa)),
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: NumerSpace.xs),
          child: Semantics(
            header: true,
            child: Text(
              AppLocalizations.of(context)!.studyCoursesTitle,
              style: context.text.heading,
            ),
          ),
        ),
      ],
    ),
  );

  // what has no figure yet stays reachable as a row
  Widget _modules(ModuleDescriptor? gpa) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      // the row brings its own inset, which is a little smaller
      padding: const EdgeInsets.symmetric(
        horizontal: _sidePadding - NumerSpace.lg,
      ),
      child: Column(
        children: [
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

  Widget _noCourses() => Padding(
    padding: EdgeInsets.fromLTRB(
      _sidePadding,
      0,
      _sidePadding,
      tabBarClearance(context),
    ),
    child: Center(
      child: Text(
        AppLocalizations.of(context)!.noCoursesYet,
        textAlign: TextAlign.center,
        style: context.text.heading.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}
