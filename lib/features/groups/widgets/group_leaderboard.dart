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

import '../data/group_service.dart';
import '../data/leaderboard_watch.dart';
import '../data/member_ranking.dart';
import '../data/unlisted_member.dart';
import '../models/group_statistics.dart';
import 'leaderboard/leaderboard_board.dart';
import 'user_subjects_bottom_sheet.dart';

class GroupLeaderboard extends StatefulWidget {
  const GroupLeaderboard({
    super.key,
    required this.groupId,
    required this.currentUserId,
    this.whenAlone,
  });

  final String groupId;
  final String currentUserId;

  // stands under the podium while nobody else is in the group
  final Widget? whenAlone;

  @override
  State<GroupLeaderboard> createState() => _GroupLeaderboardState();
}

class _GroupLeaderboardState extends State<GroupLeaderboard> {
  late final _watch = LeaderboardWatch(
    context.read<GroupService>(),
    widget.groupId,
  );
  bool _isOpening = false;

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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModeSwitch(
            labels: [l10n.today, l10n.week, l10n.month],
            selected: _watch.period.index,
            onSelect: _choose,
          ),
          const SizedBox(height: 6),
          Text(
            _range(l10n),
            textAlign: TextAlign.center,
            style: context.text.label,
          ),
          _board(l10n),
        ],
      );
    },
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
    if (known == null) return const NumerSkeleton();
    final uid = widget.currentUserId;
    // under a full board your place is not known
    final members = isListed(known, uid) || known.length >= leaderboardLimit
        ? known
        : rankedWithYou(known, _unlisted(uid));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LeaderboardBoard(
          groupId: widget.groupId,
          members: members,
          uid: uid,
          onOpen: _open,
        ),
        if (members.length == 1) ?widget.whenAlone,
      ],
    );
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
