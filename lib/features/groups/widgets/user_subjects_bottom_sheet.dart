import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/spring_size.dart';

import '../data/group_service.dart';
import '../data/public_profile_source.dart';
import '../models/group_statistics.dart';
import '../models/public_profile.dart';
import 'member_courses.dart';
import 'member_profile.dart';

Future<void> showMemberSheet(
  BuildContext context, {
  required String groupId,
  required MemberStudyData member,
  required StatisticsPeriod period,
  required MemberSubjectStats? stored,
}) => showNumerCappedSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isPageColoured: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(NumerRadius.tile)),
  ),
  builder: (_) => UserSubjectsBottomSheet(
    groupId: groupId,
    member: member,
    period: period,
    stored: stored,
  ),
);

// who a member is and what they studied in the period
class UserSubjectsBottomSheet extends StatefulWidget {
  const UserSubjectsBottomSheet({
    super.key,
    required this.groupId,
    required this.member,
    required this.period,
    this.stored,
  });

  final String groupId;
  final MemberStudyData member;
  final StatisticsPeriod period;

  // what the phone knew when the sheet opened
  final MemberSubjectStats? stored;

  @override
  State<UserSubjectsBottomSheet> createState() =>
      _UserSubjectsBottomSheetState();
}

class _UserSubjectsBottomSheetState extends State<UserSubjectsBottomSheet> {
  StreamSubscription<MemberSubjectStats>? _statistics;
  StreamSubscription<PublicProfile?>? _profiles;
  late MemberSubjectStats? _stats = widget.stored;
  late bool _isUpdating;
  bool _failed = false;
  PublicProfile? _profile;
  bool _hasProfile = false;

  @override
  void initState() {
    super.initState();
    final service = context.read<GroupService>();
    final member = widget.member;
    _isUpdating =
        _stats?.totalSeconds != member.studyTimeSeconds ||
        service.isMemberStatsStale(
          groupId: widget.groupId,
          userId: member.userId,
          period: widget.period,
        );
    _watchStatistics();
    _profiles = context
        .read<PublicProfileSource>()
        .watch(member.userId)
        // the source retries, so the sheet keeps what it shows meanwhile
        .handleError((Object _) {}, test: (e) => e is FirebaseException)
        .listen((profile) {
          setState(() {
            _hasProfile = true;
            _profile = profile ?? _profile;
          });
        });
  }

  void _watchStatistics() {
    _statistics?.cancel();
    _statistics = context
        .read<GroupService>()
        .watchMemberStats(
          groupId: widget.groupId,
          targetUserId: widget.member.userId,
          period: widget.period,
          forceRefresh: _isUpdating,
          onDeltaApplied: () {
            if (mounted) setState(() => _isUpdating = false);
          },
        )
        .listen(
          (stats) => setState(() => _stats = stats),
          onError: (Object _) => setState(() {
            _isUpdating = false;
            _failed = true;
          }),
        );
  }

  void _retry() {
    setState(() {
      _isUpdating = true;
      _failed = false;
    });
    _watchStatistics();
  }

  @override
  void dispose() {
    _statistics?.cancel();
    _profiles?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NumerSpace.sm),
        Center(
          child: Container(
            width: 36,
            height: 5,
            decoration: BoxDecoration(
              color: scheme.outlineVariant,
              borderRadius: BorderRadius.circular(NumerRadius.full),
            ),
          ),
        ),
        // the head scrolls too, large text would leave the courses no room
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, NumerSpace.md),
                  child: SpringSize(
                    child: MemberProfile(
                      member: widget.member,
                      profile: _profile,
                      isLoading: !_hasProfile,
                    ),
                  ),
                ),
                Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
                NumerStepMorph(child: _courses(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _courses(BuildContext context) {
    final stats = _stats;
    final hasCourses = stats?.subjectStats.values.any((s) => s.seconds > 0);
    if (hasCourses ?? false) return MemberCourses(stats: stats!);
    // an empty first answer only says that the phone knows nothing yet
    if (_isUpdating) return const MemberCoursesSkeleton();
    final l10n = AppLocalizations.of(context)!;
    if (_failed) {
      return NumerErrorState(
        message: l10n.unableToLoadGroup,
        retryLabel: l10n.retry,
        onRetry: _retry,
      );
    }
    return NumerEmptyState(message: l10n.noDataAvailable);
  }
}
