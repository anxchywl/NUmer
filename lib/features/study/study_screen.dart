import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import 'course_sheet.dart';
import 'semester_actions.dart';
import 'semester_chooser.dart';
import 'statistics_screen.dart';
import 'study_grades.dart';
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
    with SingleTickerProviderStateMixin {
  // only looked at here, the current semester stays what it is
  String? _semesterId;
  String? _shownId;
  bool _isChoosing = false;
  final _header = GlobalKey();
  final _statistics = GlobalKey();
  final _add = GlobalKey();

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
  void dispose() {
    _arrival.dispose();
    _turn.dispose();
    super.dispose();
  }

  void _open(Widget screen) => Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  bool _hasGrades(GradesOverview? grades) =>
      grades?.semesters.any((semester) => semester.courses.isNotEmpty) ?? false;

  SemesterResult? _semester(GradesOverview? grades) =>
      grades?.semesters.where((s) => s.id == _semesterId).firstOrNull ??
      grades?.current;

  bool _isOver(GradesOverview? grades) =>
      _semester(grades)?.id != grades?.current?.id;

  bool _isEmpty(List<Course> courses, GradesOverview grades) =>
      !courses.any((course) => grades.isIn(_semester(grades)!.id, course.id));

  // the ones after the current semester are only prepared
  bool _isEarlier(GradesOverview grades) {
    int place(SemesterResult? semester) =>
        grades.semesters.indexWhere((s) => s.id == semester?.id);
    return place(_semester(grades)) > place(grades.current);
  }

  Rect _placeOf(GlobalKey key) {
    final box = key.currentContext!.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _choose(
    List<SemesterResult> choices,
    SemesterResult? semester,
  ) async {
    final header = _header.currentContext?.findRenderObject();
    final top = header is RenderSliver ? header.geometry?.paintExtent : null;
    if (_isChoosing || top == null) return;
    _shownId = semester?.id;
    setState(() => _isChoosing = true);
    await showSemesterChooser(
      context,
      top: top,
      actions: (remove: _placeOf(_statistics), add: _placeOf(_add)),
      semesters: choices,
      chosen: semester?.id,
      onPick: (id) => _show(id, choices),
      onAdd: _addSemester,
      onRemove: _removeSemester,
    );
    if (mounted) setState(() => _isChoosing = false);
  }

  Future<void> _addSemester(Term term) async {
    final name = term.name(AppLocalizations.of(context)!);
    final store = context.read<GradesStore>();
    final id = await store.addSemester(readGradesUid(context), term, name);
    if (!mounted || id == null) return;
    setState(() => _semesterId = id);
    if (!MediaQuery.disableAnimationsOf(context)) _turn.forward(from: 0);
  }

  Future<void> _removeSemester(String id) async {
    final l10n = AppLocalizations.of(context)!;
    final uid = readGradesUid(context);
    final store = context.read<GradesStore>();
    final grades = store.overview(uid);
    final semester = grades.semesters.where((s) => s.id == id).firstOrNull;
    if (semester == null) return;
    final courses = context.read<AppState>().courses;
    final isSure = await showNumerConfirm(
      context,
      title: l10n.courseDeleteTitle(semesterTitle(l10n, semester)),
      body: l10n.semesterRemoveBody(
        courses.where((course) => grades.isIn(id, course.id)).length,
      ),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!isSure || !mounted) return;
    await store.removeSemester(uid, id);
    if (mounted) setState(() => _semesterId = null);
  }

  // a course added while looking at a semester belongs to it
  void _addCourse(SemesterResult? semester) {
    final store = context.read<GradesStore>();
    final uid = readGradesUid(context);
    unawaited(
      showAddCourseSheet(
        context,
        onAdded: semester == null
            ? null
            : (id) => store.placeCourse(uid, id, semester.id),
      ),
    );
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
    // an account that is still loading has no courses either
    final isEmpty = hasCourses
        ? isOver && _isEmpty(state.courses, grades.overview!)
        : state.isHydrated;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          ShellHeader(
            key: _header,
            title: _title(l10n, grades.overview),
            actions: [
              HeaderActionSlot(
                key: _statistics,
                isAway: _isChoosing,
                child: NumerIconAction(
                  icon: const Icon(Icons.bar_chart_rounded),
                  tooltip: l10n.statistics,
                  onPressed: () => _open(const StatisticsScreen()),
                ),
              ),
              HeaderActionSlot(
                key: _add,
                isAway: _isChoosing,
                child: NumerIconAction(
                  icon: const Icon(Icons.add),
                  tooltip: l10n.addCourse,
                  onPressed: () => _addCourse(_semester(grades.overview)),
                ),
              ),
            ],
          ),
          const SliverToBoxAdapter(
            child: ActiveSessionBar(
              onOpen: openCourseSheet,
              sideInset: _sidePadding,
            ),
          ),
          if (hasCourses && !isEmpty)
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
                ],
              ),
            ),
          SliverToBoxAdapter(
            child: _modules(
              hasCourses && !_hasGrades(grades.overview) ? gpa : null,
            ),
          ),
          if (isEmpty)
            SliverFadeTransition(
              opacity: _arrival,
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: _nothing(),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.only(bottom: tabBarClearance(context)),
            ),
        ],
      ),
    );
  }

  Widget _title(AppLocalizations l10n, GradesOverview? grades) {
    if (grades == null) return Text(l10n.navStudy);
    final semester = _semester(grades);
    return SemesterTitle(
      semester: semester,
      isOpen: _isChoosing,
      onTap: () => _choose(grades.semesters, semester),
    );
  }

  Widget _courses(
    List<Course> courses,
    StudyGrades grades, {
    required bool isOver,
  }) {
    final semester = isOver ? _semester(grades.overview) : null;
    final l10n = AppLocalizations.of(context)!;
    return CourseListSliver(
      hidden: semester == null
          ? grades.earlier
          : {
              for (final course in courses)
                if (!grades.overview!.isIn(semester.id, course.id)) course.id,
            },
      marks: grades.marks(l10n),
      unmarked: grades.overview == null
          ? null
          : _isEarlier(grades.overview!)
          ? l10n.courseNoGrade
          : l10n.courseInProgress,
      slide: _slide,
      onOpenCourse: (course) => openCourseSheet(context, course),
    );
  }

  Widget _top(GradesOverview? grades, ModuleDescriptor? gpa) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_hasGrades(grades) && gpa != null)
          GpaSection(
            semester: _semester(grades),
            onTap: () => widget.onOpenModule(gpa),
          ),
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
                onTap: () => widget.onOpenModule(module),
              ),
        ],
      ),
    );
  }

  Widget _nothing() => Padding(
    padding: EdgeInsets.fromLTRB(
      _sidePadding,
      0,
      _sidePadding,
      tabBarClearance(context),
    ),
    child: Center(
      child: Text(
        AppLocalizations.of(context)!.studyNothingYet,
        textAlign: TextAlign.center,
        style: context.text.heading.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}
