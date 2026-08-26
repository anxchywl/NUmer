import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/page_title.dart';

import '../data/study_session.dart';
import '../session_dates.dart';
import '../widgets/add_time_sheet.dart';
import '../widgets/session_row.dart';
import '../widgets/session_sheet.dart';

const _sidePadding = 18.0;

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    this.startLocal,
    this.endLocal,
    this.courseId,
    this.scope,
    this.includes,
  });

  final DateTime? startLocal;
  final DateTime? endLocal;
  final String? courseId;

  // what the courses have in common, for the title
  final String? scope;
  final bool Function(String courseId)? includes;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with StudyLoader<HistoryScreen, StudySessions> {
  // the courses can be others now
  @override
  void didUpdateWidget(HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    refreshStudy();
  }

  // without any course the sheet says to add one first
  bool _canAddTime(Iterable<Course> courses) {
    final completed = watchCompletedCourses(context);
    final shown = courses.where(
      (course) => widget.includes?.call(course.id) ?? true,
    );
    return shown.isEmpty ||
        shown.any((course) => !completed.contains(course.id));
  }

  @override
  Future<StudySessions> loadStudy(AppState state) => loadSessions(
    courseId: widget.courseId,
    from: widget.startLocal,
    to: widget.endLocal,
    includes: widget.includes,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final courses = {
      for (final course in context.watch<AppState>().courses) course.id: course,
    };
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            titleSpacing: 0,
            title: PageTitle(l10n.history, scope: widget.scope),
            actions: [
              if (_canAddTime(courses.values))
                NumerIconAction(
                  tooltip: l10n.addTime,
                  icon: const Icon(Icons.add),
                  onPressed: () => showAddTimeSheet(
                    context,
                    day: widget.startLocal,
                    includes: widget.includes,
                  ),
                ),
              const SizedBox(width: NumerSpace.xs),
            ],
          ),
          ..._sessions(context, courses),
        ],
      ),
    );
  }

  List<Widget> _sessions(BuildContext context, Map<String, Course> courses) {
    final sessions = study;
    if (sessions == null) {
      return const [SliverToBoxAdapter(child: NumerSkeleton())];
    }
    final filter = _filter(context, courses);
    final days = sessions.days;
    return [
      if (filter.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _sidePadding,
              vertical: NumerSpace.sm,
            ),
            child: Text(filter, style: context.text.itemStrong),
          ),
        ),
      if (days.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: _empty(context, isFiltered: filter.isNotEmpty),
        )
      else
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            _sidePadding,
            NumerSpace.sm,
            _sidePadding,
            NumerSpace.xl + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverList.separated(
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(height: 20),
            itemBuilder: (context, index) =>
                _Day(day: days[index], courses: courses),
          ),
        ),
    ];
  }

  String _filter(BuildContext context, Map<String, Course> courses) {
    final start = widget.startLocal;
    return [
      if (start != null) dayName(AppLocalizations.of(context)!, start),
      ?courses[widget.courseId]?.name,
    ].join(', ');
  }

  Widget _empty(BuildContext context, {required bool isFiltered}) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(_sidePadding),
        child: Text(
          isFiltered ? l10n.sessionsFound(0) : l10n.studyNoSessions,
          textAlign: TextAlign.center,
          style: context.text.heading.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.courses});

  final SessionDay day;
  final Map<String, Course> courses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = context.text.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(dayName(l10n, day.day), style: style),
              ),
            ),
            Text(
              formatDuration(l10n, totalSeconds(day.sessions)),
              style: style,
            ),
          ],
        ),
        const SizedBox(height: NumerSpace.xs),
        for (final session in day.sessions) _row(context, l10n, session),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    StudySession session,
  ) {
    // a session can reach this device before its course does
    final course = courses[session.courseId];
    final name = course?.name ?? l10n.courseFallback;
    return SessionRow(
      key: ValueKey(session.id),
      color: course?.color ?? Theme.of(context).colorScheme.outline,
      title: name,
      details: [clockTime(l10n, session.start), session.note],
      seconds: session.seconds,
      onTap: () => showSessionSheet(context, session, courseName: name),
    );
  }
}
