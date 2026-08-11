import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/group_service.dart';
import '../invites/invite_sheet.dart';
import '../models/group.dart';
import '../screens/manage_group_screen.dart';
import 'group_leaderboard.dart';
import 'group_tile.dart';
import 'invite_tile.dart';

// the switch is touched 2 higher than it is drawn
const _switchGap = 12.0;

// a group you are in, with its leaderboard
class GroupSection extends StatefulWidget {
  const GroupSection({super.key, required this.membership, required this.uid});

  final GroupMembership membership;
  final String uid;

  @override
  State<GroupSection> createState() => _GroupSectionState();
}

class _GroupSectionState extends State<GroupSection> {
  late Stream<Group?> _group = _watch();

  Stream<Group?> _watch() =>
      context.read<GroupService>().watchGroup(widget.membership.groupId);

  void _manage() {
    if (ModalRoute.of(context)?.isCurrent == false) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => ManageGroupScreen(groupId: widget.membership.groupId),
      ),
    );
  }

  void _invite(Group group) {
    if (ModalRoute.of(context)?.isCurrent == false) return;
    unawaited(
      showInviteSheet(context, groupId: group.id, isPublic: group.isPublic),
    );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Group?>(
    stream: _group,
    builder: (context, snapshot) {
      final l10n = AppLocalizations.of(context)!;
      if (snapshot.hasError) {
        return NumerErrorState(
          message: l10n.unableToLoadGroup,
          retryLabel: l10n.retry,
          onRetry: () => setState(() => _group = _watch()),
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const NumerSkeleton();
      }
      final group = snapshot.data;
      if (group == null) return NumerEmptyState(message: l10n.groupNotFound);
      return _content(l10n, group);
    },
  );

  Widget _content(AppLocalizations l10n, Group group) {
    final isOwner = group.createdBy == widget.uid;
    final isAdmin = widget.membership.isAdmin;
    // a member may only pass on what anybody can find
    final onInvite = isAdmin || group.isPublic ? () => _invite(group) : null;
    final isAlone = group.memberCount <= 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTile(
          name: group.name,
          role: isOwner
              ? l10n.owner
              : isAdmin
              ? l10n.administrator
              : l10n.memberLabel,
          onManage: _manage,
          onInvite: isAlone ? null : onInvite,
        ),
        const SizedBox(height: _switchGap),
        GroupLeaderboard(
          groupId: group.id,
          currentUserId: widget.uid,
          // the ranking leaves out members who have not studied since they joined
          whenAlone: isAlone ? InviteTile(onInvite: onInvite) : null,
        ),
      ],
    );
  }
}
