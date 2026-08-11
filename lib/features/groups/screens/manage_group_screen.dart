import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/centred_box.dart';

import '../data/group_service.dart';
import '../invites/invite_sheet.dart';
import '../models/group.dart';
import '../widgets/group_button.dart';
import '../widgets/groups_page.dart';
import '../widgets/manage/end_group_action.dart';
import '../widgets/manage/group_members.dart';
import '../widgets/manage/group_settings_form.dart';

class ManageGroupScreen extends StatefulWidget {
  const ManageGroupScreen({super.key, required this.groupId});

  final String groupId;

  @override
  State<ManageGroupScreen> createState() => _ManageGroupScreenState();
}

class _ManageGroupScreenState extends State<ManageGroupScreen> {
  StreamSubscription<Group?>? _groups;
  StreamSubscription<GroupMembership?>? _memberships;
  String? _uid;
  Group? _group;
  GroupMembership? _membership;
  bool _hasGroup = false;
  bool _hasMembership = false;
  bool _failed = false;
  bool _isEnding = false;

  // what arrived while the group goes away, the page keeps what it showed
  final _held = <VoidCallback>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.watch<AuthController>().currentUser?.uid;
    if (uid == _uid) return;
    _uid = uid;
    _watch();
  }

  @override
  void dispose() {
    _groups?.cancel();
    _memberships?.cancel();
    super.dispose();
  }

  void _watch() {
    _groups?.cancel();
    _memberships?.cancel();
    _hasGroup = _hasMembership = _failed = false;
    _held.clear();
    final uid = _uid;
    if (uid == null) return;
    final service = context.read<GroupService>();
    _groups = service.watchGroup(widget.groupId).listen((group) {
      _update(() {
        _group = group;
        _hasGroup = true;
      });
    }, onError: _onError);
    _memberships = service.watchMembershipForUser(uid, widget.groupId).listen((
      membership,
    ) {
      _update(() {
        _membership = membership;
        _hasMembership = true;
      });
    }, onError: _onError);
  }

  void _onError(Object _) => _update(() => _failed = true);

  void _update(VoidCallback change) =>
      _isEnding ? _held.add(change) : setState(change);

  // the end can fail here and still have happened on the server
  void _stay() => setState(() {
    _isEnding = false;
    for (final change in _held) {
      change();
    }
    _held.clear();
  });

  Future<void> _end({required bool isOwner}) async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<GroupService>();
    final confirmed = await showConfirmBox(
      context,
      title: isOwner ? l10n.deleteGroupTitle : l10n.leaveGroupTitle,
      body: isOwner
          ? l10n.deleteGroupMessage
          : _group?.isPublic ?? true
          ? l10n.leavePublicGroupMessage
          : l10n.leavePrivateGroupMessage,
      verb: isOwner ? l10n.delete : l10n.leave,
    );
    if (!confirmed || !mounted || _isEnding) return;
    final name = _group?.name ?? '';
    final under = Navigator.of(context).context;
    setState(() => _isEnding = true);
    try {
      isOwner
          ? await service.deleteGroup(widget.groupId)
          : await service.leaveGroup(widget.groupId);
      if (mounted) closeGroupsPage(context);
      if (under.mounted) {
        showAppMessage(
          under,
          isOwner ? l10n.groupDeleted : l10n.groupLeft(name),
        );
      }
    } on Object {
      if (!mounted) return;
      showAppMessage(
        context,
        isOwner ? l10n.failedToDeleteGroup : l10n.failedToLeaveGroup,
        isError: true,
      );
      _stay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (uid, group, membership) = (_uid, _group, _membership);
    if (uid == null) return _message(l10n, l10n.signInToManage);
    // a removed member is also refused the group, so this comes first
    if (_hasMembership && membership == null) {
      return _message(l10n, l10n.noLongerMember);
    }
    if (_failed) {
      return _page(l10n, [
        SliverToBoxAdapter(
          child: NumerErrorState(
            message: l10n.unableToLoadGroup,
            retryLabel: l10n.retry,
            onRetry: () => setState(_watch),
          ),
        ),
      ]);
    }
    if (_hasGroup && group == null) return _message(l10n, l10n.groupNotFound);
    if (group == null || membership == null || !_hasGroup || !_hasMembership) {
      return _page(l10n, const [SliverToBoxAdapter(child: NumerSkeleton())]);
    }
    final isOwner = group.createdBy == uid;
    return GroupsPage(
      title: l10n.manageGroup,
      action: EndGroupAction(
        isOwner: isOwner,
        isEnding: _isEnding,
        onTap: () => _end(isOwner: isOwner),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: GroupSettingsForm(
            key: ValueKey(uid),
            group: group,
            isAdmin: membership.isAdmin,
          ),
        ),
        if (membership.isAdmin || group.isPublic)
          SliverToBoxAdapter(child: _invite(l10n, group)),
        GroupMembers(group: group, uid: uid, isAdmin: membership.isAdmin),
      ],
    );
  }

  Widget _invite(AppLocalizations l10n, Group group) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.sm),
    child: GroupButton(
      label: l10n.inviteFriends,
      isTonal: true,
      onTap: _isEnding
          ? null
          : () => unawaited(
              showInviteSheet(
                context,
                groupId: group.id,
                isPublic: group.isPublic,
              ),
            ),
    ),
  );

  Widget _page(AppLocalizations l10n, List<Widget> slivers) =>
      GroupsPage(title: l10n.manageGroup, slivers: slivers);

  Widget _message(AppLocalizations l10n, String message) => _page(l10n, [
    SliverToBoxAdapter(child: NumerEmptyState(message: message)),
  ]);
}
