import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'course_page_header.dart';
import 'course_study.dart';
import 'course_week.dart';
import 'study_grades.dart';

const _sidePadding = 18.0;
const _fewSessions = 3;

Future<void> openCoursePage(BuildContext context, Course course) =>
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute<void>(builder: (_) => CoursePage(course: course)));

class CoursePage extends StatefulWidget {
  const CoursePage({super.key, required this.course});

  final Course course;

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage>
    with StudyLoader<CoursePage, CourseStudy> {
  late Course _course = widget.course;
  bool _isClosing = false;
  bool _showsAll = false;

  @override
  Future<CourseStudy> loadStudy(AppState state) =>
      loadCourseStudy(state, widget.course.id, DateTime.now());

  // deleted on another device, or the account that owns it is gone
  void _closeLater() {
    if (_isClosing) return;
    _isClosing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      // a sheet of this page goes with it
      Navigator.of(context)
        ..popUntil((other) => identical(other, route))
        ..pop();
    });
  }

  Future<void> _delete() async {
    final state = context.read<AppState>();
    final navigator = Navigator.of(context);
    if (!await confirmDeleteCourse(context, _course) || !mounted) return;
    _isClosing = true;
    navigator.pop();
    await state.removeCourse(_course.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final live = state.courses
        .where((course) => course.id == widget.course.id)
        .firstOrNull;
    // the page keeps what it showed while it slides away
    if (live == null) {
      _closeLater();
    } else {
      _course = live;
    }
    final hasGrades = isGpaVisible(context);
    final grades = StudyGrades.watch(
      context,
      state.courses,
      isVisible: hasGrades,
    );
    final isRunning = activeSessionInfo(state)?.id == _course.id;
    final isEarlier = grades.earlier.contains(_course.id);
    return Scaffold(
      appBar: CoursePageHeader(
        course: _course,
        isRunning: isRunning,
        onDelete: _delete,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              _sidePadding,
              NumerSpace.sm,
              _sidePadding,
              0,
            ),
            // not a lazy list, the timer card keeps what was typed while out of sight
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isEarlier)
                    ..._semester(context, grades.semesterOf(_course.id)),
                  // a running session can always be stopped here
                  if (!isEarlier || isRunning) ...[
                    CourseTimerCard(
                      key: const ValueKey('timer'),
                      course: _course,
                    ),
                    const SizedBox(height: NumerSpace.xxl),
                  ],
                  if (hasGrades) ...[
                    CourseGradesSection(
                      course: _course,
                      onSetCredits: isRunning
                          ? null
                          : () => showEditCourseDialog(context, _course),
                    ),
                    const SizedBox(height: NumerSpace.xxl),
                  ],
                  if (isEarlier)
                    _heading(context, AppLocalizations.of(context)!.history)
                  else
                    CourseWeek(course: _course, seconds: study?.weekSeconds),
                ],
              ),
            ),
          ),
          _sessions(context),
        ],
      ),
    );
  }

  List<Widget> _semester(BuildContext context, String name) => [
    if (name.isNotEmpty) ...[
      Text(name, style: _quiet(context)),
      const SizedBox(height: NumerSpace.lg),
    ],
  ];

  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: NumerSpace.sm),
    child: Semantics(
      header: true,
      child: Text(text, style: context.text.heading),
    ),
  );

  Widget _sessions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sessions = study?.sessions.list;
    final padding = EdgeInsets.fromLTRB(
      _sidePadding,
      0,
      _sidePadding,
      NumerSpace.xxxl + MediaQuery.paddingOf(context).bottom,
    );
    if (sessions == null || sessions.isEmpty) {
      return SliverPadding(
        padding: padding,
        sliver: SliverToBoxAdapter(
          child: Text(
            sessions == null ? '' : l10n.studyNoSessions,
            style: _quiet(context),
          ),
        ),
      );
    }
    final hasMore = !_showsAll && sessions.length > _fewSessions;
    final shown = hasMore ? _fewSessions : sessions.length;
    return SliverPadding(
      padding: padding,
      sliver: SliverList.builder(
        itemCount: shown + (hasMore ? 1 : 0),
        itemBuilder: (context, index) => index == shown
            ? _seeAll(context, l10n)
            : _session(context, l10n, sessions[index]),
      ),
    );
  }

  Widget _session(
    BuildContext context,
    AppLocalizations l10n,
    StudySession session,
  ) => SessionRow(
    key: ValueKey(session.id),
    title: dayName(l10n, session.day),
    details: [clockTime(l10n, session.start), session.note],
    seconds: session.seconds,
    onTap: () => showSessionSheet(context, session, courseName: _course.name),
  );

  Widget _seeAll(BuildContext context, AppLocalizations l10n) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: NumerPressable(
      onTap: () => setState(() => _showsAll = true),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            l10n.studySeeAll,
            style: context.text.itemStrong.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    ),
  );

  TextStyle _quiet(BuildContext context) => context.text.item.copyWith(
    fontWeight: FontWeight.w400,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}
