import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import '../data/study_session.dart';
import '../session_dates.dart';
import 'session_row.dart';
import 'session_sheet.dart';

const _sidePadding = 18.0;

// past sessions under their days, a sliver of the page that shows them
class HistorySessions extends StatefulWidget {
  const HistorySessions({super.key, this.includes});

  // all courses without it
  final bool Function(String courseId)? includes;

  @override
  State<HistorySessions> createState() => _HistorySessionsState();
}

class _HistorySessionsState extends State<HistorySessions>
    with StudyLoader<HistorySessions, StudySessions> {
  // the courses can be others now
  @override
  void didUpdateWidget(HistorySessions oldWidget) {
    super.didUpdateWidget(oldWidget);
    refreshStudy();
  }

  @override
  Future<StudySessions> loadStudy(AppState state) =>
      loadSessions(includes: widget.includes);

  @override
  Widget build(BuildContext context) {
    final days = study?.days;
    if (days == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    if (days.isEmpty) return const NoSessionsYet();
    final courses = {
      for (final course in context.watch<AppState>().courses) course.id: course,
    };
    return SliverPadding(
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
    );
  }
}

class NoSessionsYet extends StatelessWidget {
  const NoSessionsYet({super.key});

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Center(
      child: Text(
        AppLocalizations.of(context)!.studyNoSessions,
        textAlign: TextAlign.center,
        style: context.text.heading.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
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
      details: clockTime(l10n, session.start),
      seconds: session.seconds,
      onTap: () => showSessionSheet(context, session, courseName: name),
    );
  }
}
