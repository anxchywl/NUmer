import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tour_mark.dart';

import '../data/group_service.dart';
import '../invites/invite_sheet.dart';
import '../models/group.dart';
import '../screens/manage_group_screen.dart';
import 'group_leaderboard.dart';
import 'group_skeleton.dart';

// one read of a group for its name, its invite and its leaderboard
class GroupBuilder extends StatefulWidget {
  const GroupBuilder({super.key, required this.groupId, required this.builder});

  final String groupId;
  final Widget Function(
    BuildContext context,
    AsyncSnapshot<Group?> group,
    VoidCallback retry,
  )
  builder;

  @override
  State<GroupBuilder> createState() => _GroupBuilderState();
}

class _GroupBuilderState extends State<GroupBuilder> {
  late Stream<Group?> _group = _watch();

  Stream<Group?> _watch() =>
      context.read<GroupService>().watchGroup(widget.groupId);

  @override
  Widget build(BuildContext context) => StreamBuilder<Group?>(
    stream: _group,
    builder: (context, snapshot) => widget.builder(
      context,
      snapshot,
      () => setState(() => _group = _watch()),
    ),
  );
}

// the name of a group is the way to its settings
class GroupTitle extends StatelessWidget {
  const GroupTitle({super.key, required this.group});

  final Group group;

  void _manage(BuildContext context) {
    if (ModalRoute.of(context)?.isCurrent == false) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => ManageGroupScreen(groupId: group.id, known: group),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => NumerTitleButton(
    label: group.name,
    semanticLabel:
        '${group.name}, ${AppLocalizations.of(context)!.groupSettings}',
    leadsAway: true,
    onTap: () => _manage(context),
  );
}

class GroupInviteAction extends StatelessWidget {
  const GroupInviteAction({
    super.key,
    required this.group,
    required this.isAdmin,
  });

  final Group group;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) => NumerIconAction(
    tooltip: AppLocalizations.of(context)!.inviteFriends,
    icon: const Icon(Icons.person_add_alt_outlined),
    onPressed: () {
      if (ModalRoute.of(context)?.isCurrent == false) return;
      unawaited(
        showInviteSheet(
          context,
          groupId: group.id,
          canChange: isAdmin && !group.isPublic,
        ),
      );
    },
  );
}

class GroupBody extends StatelessWidget {
  const GroupBody({
    super.key,
    required this.group,
    required this.uid,
    required this.onRetry,
  });

  final AsyncSnapshot<Group?> group;
  final String uid;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (group.hasError) {
      return NumerErrorState(
        message: l10n.unableToLoadGroup,
        retryLabel: l10n.retry,
        onRetry: onRetry,
      );
    }
    if (group.connectionState == ConnectionState.waiting) {
      return const GroupSkeleton();
    }
    final known = group.data;
    if (known == null) return NumerEmptyState(message: l10n.groupNotFound);
    return TourMark(
      'groups-leaderboard',
      child: GroupLeaderboard(
        groupId: known.id,
        currentUserId: uid,
        memberCount: known.memberCount,
        hasNudges: known.rules.nudges,
      ),
    );
  }
}
