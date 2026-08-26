import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/page_title.dart';

import 'course_sheet.dart';
import 'study_grades.dart';

const _sidePadding = 18.0;

StudyGrades _watchGrades(BuildContext context) => StudyGrades.watch(
  context,
  context.watch<AppState>().courses,
  isVisible: watchGrades(context) != null,
);

// where the time went, and the way to the sessions behind it
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, this.semesterId});

  // the current one without it
  final String? semesterId;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with StudyLoader<StatisticsScreen, StudySessions> {
  // known from the first build, which comes before the first read
  StudyGrades _grades = StudyGrades.none;

  bool _includes(String courseId) =>
      _grades.includes(widget.semesterId, courseId);

  @override
  Future<StudySessions> loadStudy(AppState state) =>
      loadSessions(includes: _includes);

  void _openHistory() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _SemesterHistory(semesterId: widget.semesterId),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _grades = _watchGrades(context);
    final sessions = study?.list;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            titleSpacing: 0,
            title: PageTitle(
              l10n.statistics,
              scope: _grades.scope(l10n, widget.semesterId),
            ),
            actions: [
              NumerIconAction(
                tooltip: l10n.history,
                icon: const Icon(Icons.history),
                onPressed: _openHistory,
              ),
              const SizedBox(width: NumerSpace.xs),
            ],
          ),
          if (sessions == null)
            const SliverToBoxAdapter(child: SizedBox.shrink())
          else if (sessions.isEmpty)
            SliverFillRemaining(hasScrollBody: false, child: _empty(l10n))
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                _sidePadding,
                NumerSpace.sm,
                _sidePadding,
                NumerSpace.xl + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverToBoxAdapter(
                child: StudyStatistics(
                  onOpenCourse: openCourseSheet,
                  includes: _includes,
                  // an earlier semester has nothing to show for this week
                  opensOn: _grades.isCurrent(widget.semesterId)
                      ? null
                      : sessions.first.day,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _empty(AppLocalizations l10n) => Center(
    child: Text(
      l10n.studyNoSessions,
      textAlign: TextAlign.center,
      style: context.text.heading.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class _SemesterHistory extends StatelessWidget {
  const _SemesterHistory({required this.semesterId});

  final String? semesterId;

  @override
  Widget build(BuildContext context) {
    final grades = _watchGrades(context);
    return HistoryScreen(
      scope: grades.scope(AppLocalizations.of(context)!, semesterId),
      includes: (courseId) => grades.includes(semesterId, courseId),
    );
  }
}
