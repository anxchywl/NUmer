import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/stats/stats.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/page_title.dart';

import 'course_sheet.dart';
import 'page_turn.dart';
import 'study_grades.dart';

const _sidePadding = 18.0;

// where the time went, it turns into the sessions behind it and back
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, this.semesterId});

  // the current one without it
  final String? semesterId;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with
        SingleTickerProviderStateMixin,
        StudyLoader<StatisticsScreen, StudySessions> {
  late final _turn = PageTurn(vsync: this);
  final _scroll = ScrollController();

  // known from the first build, which comes before the first read
  StudyGrades _grades = StudyGrades.none;

  @override
  void initState() {
    super.initState();
    // each side starts from its top
    _turn.onSwap = () {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    };
  }

  @override
  void dispose() {
    _turn.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _includes(String courseId) =>
      _grades.includes(widget.semesterId, courseId);

  @override
  Future<StudySessions> loadStudy(AppState state) =>
      loadSessions(includes: _includes);

  void _turnTo({required bool history}) => _turn.show(
    second: history,
    isAnimated: !MediaQuery.disableAnimationsOf(context),
  );

  @override
  Widget build(BuildContext context) {
    _grades = StudyGrades.watch(context, context.watch<AppState>().courses);
    final canAdd = watchCanAddTime(context, includes: _includes);
    return ListenableBuilder(
      listenable: _turn,
      builder: (context, _) => PopScope(
        canPop: !_turn.isSecond,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _turnTo(history: false);
        },
        child: Scaffold(
          body: PageTurnEdge(
            turn: _turn,
            child: CustomScrollView(
              controller: _scroll,
              slivers: [
                _bar(context, canAdd: canAdd),
                TurningSliver(turn: _turn, sliver: _statistics(context)),
                if (_turn.hasSecond)
                  TurningSliver(
                    turn: _turn,
                    isSecond: true,
                    sliver: HistorySessions(includes: _includes),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, {required bool canAdd}) {
    final l10n = AppLocalizations.of(context)!;
    final isHistory = _turn.isSecond;
    return SliverAppBar(
      titleSpacing: 0,
      title: PageTitle(
        isHistory ? l10n.history : l10n.statistics,
        scope: _grades.scope(l10n, widget.semesterId),
      ),
      actions: [
        TurningAction(
          child: !isHistory
              ? NumerIconAction(
                  key: const ValueKey('history'),
                  tooltip: l10n.history,
                  icon: const Icon(Icons.history),
                  onPressed: () => _turnTo(history: true),
                )
              : canAdd
              ? NumerIconAction(
                  key: const ValueKey('add'),
                  tooltip: l10n.addTime,
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      showAddTimeSheet(context, includes: _includes),
                )
              : const SizedBox.square(key: ValueKey('none'), dimension: 48),
        ),
        const SizedBox(width: NumerSpace.xs),
      ],
    );
  }

  Widget _statistics(BuildContext context) {
    final sessions = study?.list;
    if (sessions == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    if (sessions.isEmpty) return const NoSessionsYet();
    return SliverPadding(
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
    );
  }
}
