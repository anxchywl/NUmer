import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'course_sheet.dart';

const _sidePadding = 18.0;

// where the time went, and the way to the sessions behind it
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with StudyLoader<StatisticsScreen, StudySessions> {
  @override
  Future<StudySessions> loadStudy(AppState state) => loadSessions();

  void _openHistory() => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const HistoryScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            titleSpacing: 0,
            title: Text(l10n.statistics),
            actions: [
              NumerIconAction(
                tooltip: l10n.history,
                icon: const Icon(Icons.history),
                onPressed: _openHistory,
              ),
              const SizedBox(width: NumerSpace.xs),
            ],
          ),
          if (study?.list.isEmpty ?? false)
            SliverFillRemaining(hasScrollBody: false, child: _empty(l10n))
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                _sidePadding,
                NumerSpace.sm,
                _sidePadding,
                NumerSpace.xl + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: const SliverToBoxAdapter(
                child: StudyStatistics(onOpenCourse: openCourseSheet),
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
