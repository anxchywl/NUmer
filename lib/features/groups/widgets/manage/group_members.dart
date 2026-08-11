import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/centred_box.dart';

import '../../data/group_invites.dart';
import '../../data/group_service.dart';
import '../../models/group.dart';
import '../user_profile_tile.dart';
import 'member_label.dart';

const _tileGap = 14.0;

// everybody in the group, and what you may do about them
class GroupMembers extends StatefulWidget {
  const GroupMembers({
    super.key,
    required this.group,
    required this.uid,
    required this.isAdmin,
  });

  final Group group;
  final String uid;
  final bool isAdmin;

  @override
  State<GroupMembers> createState() => _GroupMembersState();
}

class _GroupMembersState extends State<GroupMembers> {
  late Stream<List<GroupMember>> _members = _watch();

  // members whose change is still on its way
  final _busy = <String>{};

  bool get _isOwner => widget.group.createdBy == widget.uid;

  Stream<List<GroupMember>> _watch() =>
      context.read<GroupService>().watchGroupMembers(widget.group.id);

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
    final (groupId, memberId) = (widget.group.id, member.userId);
    return member.role == GroupRole.admin
        ? _change(
            memberId,
            (service) =>
                service.demoteToMember(groupId: groupId, memberId: memberId),
            done: l10n.adminDemoted,
            failed: l10n.failedToDemote,
          )
        : _change(
            memberId,
            (service) =>
                service.promoteToAdmin(groupId: groupId, memberId: memberId),
            done: l10n.memberPromoted,
            failed: l10n.failedToPromote,
          );
  }

  Future<void> _remove(GroupMember member) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showConfirmBox(
      context,
      title: l10n.removeMemberTitle,
      body: widget.group.isPublic
          ? l10n.removeMemberMessage
          : '${l10n.removeMemberMessage} ${l10n.removeMemberInvite}',
      verb: l10n.removeMemberAction,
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
      return SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: _heading(l10n, members?.length ?? widget.group.memberCount),
          ),
          if (snapshot.hasError)
            SliverToBoxAdapter(
              child: NumerErrorState(
                message: l10n.unableToLoadMembers,
                retryLabel: l10n.retry,
                onRetry: () => setState(() => _members = _watch()),
              ),
            )
          else if (members == null)
            const SliverToBoxAdapter(child: NumerSkeleton())
          else if (members.isEmpty)
            SliverToBoxAdapter(
              child: NumerEmptyState(message: l10n.noMembersYetLabel),
            )
          else
            SliverList.separated(
              itemCount: members.length,
              separatorBuilder: (_, _) => const SizedBox(height: _tileGap),
              itemBuilder: (_, index) => _tile(l10n, members[index]),
            ),
        ],
      );
    },
  );

  Widget _heading(AppLocalizations l10n, int count) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.xxl, bottom: NumerSpace.md),
    child: Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: l10n.membersTitle,
              style: context.text.itemStrong.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            TextSpan(text: '  ($count)', style: context.text.label),
          ],
        ),
      ),
    ),
  );

  Widget _tile(AppLocalizations l10n, GroupMember member) {
    final isMemberAdmin = member.role == GroupRole.admin;
    final isMemberOwner = member.userId == widget.group.createdBy;
    final isYou = member.userId == widget.uid;
    final canRemove =
        !isYou &&
        !isMemberOwner &&
        (_isOwner || widget.isAdmin && !isMemberAdmin);
    return UserProfileTile(
      key: ValueKey(member.userId),
      userId: member.userId,
      label: canRemove
          ? null
          : isYou
          ? MemberLabel(
              isMemberOwner
                  ? l10n.youOwner
                  : isMemberAdmin
                  ? l10n.youAdmin
                  : l10n.youMember,
              isYou: true,
            )
          : isMemberOwner
          ? MemberLabel(l10n.owner)
          : isMemberAdmin
          ? MemberLabel(l10n.admin)
          : null,
      actions: canRemove ? _actions(l10n, member) : const [],
    );
  }

  List<Widget> _actions(AppLocalizations l10n, GroupMember member) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final isMemberAdmin = member.role == GroupRole.admin;
    final isBusy = _busy.contains(member.userId);
    return [
      if (_isOwner)
        NumerIconAction(
          tooltip: isMemberAdmin ? l10n.demoteTooltip : l10n.makeAdminTooltip,
          onPressed: isBusy ? null : () => _changeRole(member),
          icon: Icon(
            isMemberAdmin ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
        ),
      NumerIconAction(
        tooltip: l10n.removeMember,
        onPressed: isBusy ? null : () => _remove(member),
        icon: Icon(Icons.remove_circle_outline, color: color),
      ),
    ];
  }
}
