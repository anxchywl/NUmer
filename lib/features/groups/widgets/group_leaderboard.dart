import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_app/shared/widgets/spring_size.dart';

import '../data/group_service.dart';
import '../data/leaderboard_watch.dart';
import '../data/member_ranking.dart';
import '../data/unlisted_member.dart';
import '../models/group_statistics.dart';
import 'leaderboard/leaderboard_board.dart';
import 'user_subjects_bottom_sheet.dart';

// a third of the room left on the page is above, the rest below
const _place = Alignment(0, -1 / 3);

class GroupLeaderboard extends StatefulWidget {
  const GroupLeaderboard({
    super.key,
    required this.groupId,
    required this.currentUserId,
  });

  final String groupId;
  final String currentUserId;

  @override
  State<GroupLeaderboard> createState() => _GroupLeaderboardState();
}

class _GroupLeaderboardState extends State<GroupLeaderboard> {
  late final _watch = LeaderboardWatch(
    context.read<GroupService>(),
    widget.groupId,
  );
  bool _isOpening = false;

  // of the period before, until the chosen one is read
  List<MemberStudyData>? _shown;

  @override
  void dispose() {
    _watch.dispose();
    super.dispose();
  }

  void _choose(int index) {
    final period = StatisticsPeriod.values[index];
    if (period == _watch.period) return;
    HapticFeedback.selectionClick();
    _watch.choose(period);
  }

  Future<void> _open(MemberStudyData member) async {
    // a second tap lands while the first still reads what is stored
    if (_isOpening) return;
    _isOpening = true;
    final period = _watch.period;
    final stored = await context
        .read<GroupService>()
        .getCachedMemberSubjectStats(
          groupId: widget.groupId,
          userId: member.userId,
          period: period,
        );
    _isOpening = false;
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
    await showMemberSheet(
      context,
      groupId: widget.groupId,
      member: member,
      period: period,
      stored: stored?.stats,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _watch,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      return Align(
        alignment: _place,
        heightFactor: 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _periods(l10n),
            const SizedBox(height: NumerSpace.xl),
            _board(l10n),
          ],
        ),
      );
    },
  );

  Widget _periods(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ModeSwitch(
        labels: [l10n.today, l10n.week, l10n.month],
        selected: _watch.period.index,
        onSelect: _choose,
      ),
      const SizedBox(height: 6),
      AnimatedSwitcher(
        duration: NumerMotion.of(context, NumerMotion.base),
        child: Text(
          _range(l10n),
          key: ValueKey(_watch.period),
          textAlign: TextAlign.center,
          style: context.text.label,
        ),
      ),
    ],
  );

  String _range(AppLocalizations l10n) {
    final format = DateFormat('d MMM', l10n.localeName);
    final day = _watch.day;
    final first = _watch.period.getDateRange(day).$1;
    if (first.startOfDay == day) return format.format(day);
    return l10n.groupRange(format.format(first), format.format(day));
  }

  Widget _board(AppLocalizations l10n) {
    if (_watch.hasFailed) {
      return NumerErrorState(
        message: l10n.errorLoadingLeaderboard,
        retryLabel: l10n.retry,
        onRetry: _watch.retry,
      );
    }
    final known = _watch.members;
    final members = known == null ? _shown : _shown = _withYou(known);
    if (members == null) return const NumerSkeleton();
    // the times of another period are not to be opened
    return IgnorePointer(
      ignoring: known == null,
      child: AnimatedOpacity(
        opacity: known == null ? 0.5 : 1,
        duration: NumerMotion.of(context, NumerMotion.base),
        child: SpringSize(
          child: LeaderboardBoard(
            groupId: widget.groupId,
            members: members,
            uid: widget.currentUserId,
            onOpen: _open,
          ),
        ),
      ),
    );
  }

  // under a full board your place is not known
  List<MemberStudyData> _withYou(List<MemberStudyData> known) {
    final uid = widget.currentUserId;
    return isListed(known, uid) || known.length >= leaderboardLimit
        ? known
        : rankedWithYou(known, _unlisted(uid));
  }

  // a session or a hidden course changes the state, so the time follows it
  MemberStudyData _unlisted(String uid) {
    final own = context.watch<AppState>();
    final picture = own.profileAvatarImage;
    return MemberStudyData(
      userId: uid,
      name: own.profileName ?? '',
      avatarBase64: picture == null ? null : base64Encode(picture),
      avatarIndex: own.profileAvatarIndex,
      avatarColorValue: own.profileAvatarColorValue ?? 0xFF6366F1,
      studyTimeSeconds: ownStudySeconds(uid, _watch.period, DateTime.now()),
      todayStudyTimeSeconds: 0,
      monthStudyTimeSeconds: 0,
      isLeader: false,
      isCurrentUser: true,
      dailyBreakdown: const [],
    );
  }
}
