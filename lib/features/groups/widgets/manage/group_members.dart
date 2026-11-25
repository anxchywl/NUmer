import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../../data/group_invites.dart';
import '../../data/group_service.dart';
import '../../models/group.dart';
import '../user_profile_tile.dart';
import 'member_menu.dart';

// more of them are below the screen
const _mostWaiting = 8;

// everybody in the group, and what you may do about them
class GroupMembers extends StatefulWidget {
  const GroupMembers({
    super.key,
    required this.group,
    required this.uid,
    required this.isAdmin,
    required this.onInvite,
    required this.onCount,
  });

  final Group group;
  final String uid;
  final bool isAdmin;

  // null for somebody who may not invite
  final VoidCallback? onInvite;

  final ValueChanged<int> onCount;

  @override
  State<GroupMembers> createState() => _GroupMembersState();
}

class _GroupMembersState extends State<GroupMembers> {
  late Stream<List<GroupMember>> _members = _watch();

  // members whose change is still on its way
  final _busy = <String>{};

  bool get _isOwner => widget.group.createdBy == widget.uid;

  Stream<List<GroupMember>> _watch() => context
      .read<GroupService>()
      .watchGroupMembers(widget.group.id)
      .map((members) {
        if (mounted) widget.onCount(members.length);
        return members;
      });

  Future<void> _change(
    String memberId,
    Future<void> Function(GroupService service) change, {
    required String done,
    required String failed,
  }) async {
    if (!_busy.add(memberId)) return;
    setState(() {});
    try {
      await change(context.read<GroupService>());
      if (mounted) showAppMessage(context, done);
    } on Object {
      if (mounted) showAppMessage(context, failed, isError: true);
    }
    _busy.remove(memberId);
    if (mounted) setState(() {});
  }

  Future<void> _changeRole(GroupMember member) {
    final l10n = AppLocalizations.of(context)!;
    final wasAdmin = member.role == GroupRole.admin;
    return _change(
      member.userId,
      (service) => service.setRole(
        groupId: widget.group.id,
        memberId: member.userId,
        role: wasAdmin ? GroupRole.member : GroupRole.admin,
      ),
      done: wasAdmin ? l10n.adminDemoted : l10n.memberPromoted,
      failed: wasAdmin ? l10n.failedToDemote : l10n.failedToPromote,
    );
  }

  Future<void> _makeOwner(GroupMember member) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showNumerConfirm(
      context,
      title: l10n.makeOwnerTitle,
      body: l10n.makeOwnerMessage,
      confirmLabel: l10n.makeOwner,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _change(
      member.userId,
      (service) =>
          service.makeOwner(groupId: widget.group.id, memberId: member.userId),
      done: l10n.ownerChanged,
      failed: l10n.failedToMakeOwner,
    );
  }

  Future<void> _remove(GroupMember member) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showNumerConfirm(
      context,
      title: l10n.removeMemberTitle,
      body: widget.group.isPublic
          ? l10n.removeMemberMessage
          : '${l10n.removeMemberMessage} ${l10n.removeMemberInvite}',
      confirmLabel: l10n.removeMemberAction,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final invites = context.read<GroupInvites>();
    await _change(
      member.userId,
      (service) async {
        // first, so nobody is removed while the link they know still lets them in
        if (!widget.group.isPublic) await invites.replace(widget.group.id);
        await service.removeMember(
          groupId: widget.group.id,
          memberId: member.userId,
        );
      },
      done: l10n.memberRemoved,
      failed: l10n.failedToRemoveMember,
    );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<GroupMember>>(
    stream: _members,
    builder: (context, snapshot) {
      final l10n = AppLocalizations.of(context)!;
      final members = snapshot.data;
      final count = members?.length ?? widget.group.memberCount;
      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(child: _heading(l10n, count)),
          if (snapshot.hasError)
            SliverToBoxAdapter(
              child: NumerErrorState(
                message: l10n.unableToLoadMembers,
                retryLabel: l10n.retry,
                onRetry: () => setState(() => _members = _watch()),
              ),
            )
          else if (members == null)
            SliverList.builder(
              itemCount: count.clamp(1, _mostWaiting),
              itemBuilder: (_, _) => const MemberTileSkeleton(),
            )
          else if (members.isEmpty)
            SliverToBoxAdapter(
              child: NumerEmptyState(message: l10n.noMembersYetLabel),
            )
          else
            SliverList.builder(
              itemCount: members.length,
              itemBuilder: (_, index) => _tile(l10n, members[index]),
            ),
        ],
      );
    },
  );

  Widget _heading(AppLocalizations l10n, int count) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.xl),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              // the label keeps a gap below, the icon beside it is centred
              padding: const EdgeInsets.only(top: NumerSpace.sm),
              child: NumerFormLabel(l10n.membersTitle, count: '($count)'),
            ),
          ),
          if (widget.onInvite case final onInvite?)
            Transform.translate(
              // the icon and not its target ends where the rows do
              offset: const Offset(NumerSpace.md, 0),
              child: NumerIconAction(
                tooltip: l10n.inviteFriends,
                onPressed: onInvite,
                icon: Icon(
                  Icons.person_add_alt_1_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _tile(AppLocalizations l10n, GroupMember member) {
    final isMemberAdmin = member.role == GroupRole.admin;
    final isMemberOwner = member.userId == widget.group.createdBy;
    final isYou = member.userId == widget.uid;
    final actions = _actions(l10n, member);
    return UserProfileTile(
      key: ValueKey(member.userId),
      userId: member.userId,
      label: switch ((isYou, isMemberOwner, isMemberAdmin)) {
        (true, true, _) => l10n.youOwner,
        (true, _, true) => l10n.youAdmin,
        (true, _, _) => l10n.youMember,
        (_, true, _) => l10n.owner,
        (_, _, true) => l10n.admin,
        // the way to change it has to be seen
        _ => actions.isEmpty ? null : l10n.member,
      },
      actions: actions,
    );
  }

  List<MemberAction> _actions(AppLocalizations l10n, GroupMember member) {
    final isMemberAdmin = member.role == GroupRole.admin;
    final canChange =
        member.userId != widget.uid &&
        member.userId != widget.group.createdBy &&
        !_busy.contains(member.userId) &&
        (_isOwner || widget.isAdmin && !isMemberAdmin);
    return [
      if (canChange && _isOwner)
        (
          label: isMemberAdmin ? l10n.removeAdmin : l10n.makeAdmin,
          isRemoval: false,
          run: () => _changeRole(member),
        ),
      if (canChange && _isOwner)
        (
          label: l10n.makeOwner,
          isRemoval: false,
          run: () => _makeOwner(member),
        ),
      if (canChange)
        (label: l10n.removeMember, isRemoval: true, run: () => _remove(member)),
    ];
  }
}
