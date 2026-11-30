import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../data/group_invites.dart';
import '../data/group_service.dart';
import '../invites/invite_sheet.dart';
import '../models/group.dart';
import '../widgets/groups_page.dart';
import '../widgets/manage/delete_group_action.dart';
import '../widgets/manage/end_group_action.dart';
import '../widgets/manage/group_draft.dart';
import '../widgets/manage/group_members.dart';
import '../widgets/manage/group_settings_form.dart';
import '../widgets/manage/manage_group_skeleton.dart';
import '../widgets/manage/other_group_actions.dart';
import '../widgets/manage/save_group_action.dart';

class ManageGroupScreen extends StatefulWidget {
  const ManageGroupScreen({super.key, required this.groupId, this.known});

  final String groupId;

  // how it stood on the tab, for the shape of the page while it loads
  final Group? known;

  @override
  State<ManageGroupScreen> createState() => _ManageGroupScreenState();
}

class _ManageGroupScreenState extends State<ManageGroupScreen> {
  StreamSubscription<Group?>? _groups;
  StreamSubscription<GroupMembership?>? _memberships;
  String? _uid;
  Group? _group;
  GroupMembership? _membership;
  int? _memberCount;
  bool _hasGroup = false;
  bool _hasMembership = false;
  bool _failed = false;
  GroupEnd? _ending;

  // starts over with the account, what somebody else typed is not theirs
  GroupDraft? _draft;

  final _focus = NumerSheetFocusMode();

  // what arrived while the group goes away, the page keeps what it showed
  final _held = <VoidCallback>[];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.watch<AuthController>().currentUser?.uid;
    if (uid == _uid) return;
    _uid = uid;
    _dropDraft();
    _watch();
  }

  @override
  void dispose() {
    _groups?.cancel();
    _memberships?.cancel();
    _draft?.dispose();
    _focus.dispose();
    super.dispose();
  }

  // the form that shows it is only gone after this frame
  void _dropDraft() {
    final old = _draft;
    _draft = null;
    if (old == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _setGroup(Group? group) {
    _group = group;
    _hasGroup = true;
    if (group == null) return;
    final draft = _draft;
    draft == null ? _draft = GroupDraft(group) : draft.follow(group);
  }

  void _watch() {
    _groups?.cancel();
    _memberships?.cancel();
    _hasGroup = _hasMembership = _failed = false;
    _memberCount = null;
    _held.clear();
    final uid = _uid;
    if (uid == null) return;
    final service = context.read<GroupService>();
    _groups = service.watchGroup(widget.groupId).listen((group) {
      _update(() => _setGroup(group));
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
      _ending != null ? _held.add(change) : setState(change);

  // the end can fail here and still have happened on the server
  void _stay() => setState(() {
    _ending = null;
    for (final change in _held) {
      change();
    }
    _held.clear();
  });

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<GroupService>();
    final invites = context.read<GroupInvites>();
    final draft = _draft!;
    _focus.release();
    try {
      await draft.save((name, description, visibility, rules) async {
        if (draft.closesInvite) await invites.replace(widget.groupId);
        await service.updateGroup(
          groupId: widget.groupId,
          name: name,
          description: description,
          visibility: visibility,
          rules: rules,
        );
      });
      if (mounted) showAppMessage(context, l10n.groupUpdated);
    } on Object {
      if (!mounted) return;
      showAppMessage(context, l10n.failedToUpdateGroup, isError: true);
    }
  }

  Future<bool> _confirm(AppLocalizations l10n, GroupEnd end) {
    final group = _group;
    final isOwner = group?.createdBy == _uid;
    return showNumerConfirm(
      context,
      title: end == GroupEnd.delete
          ? l10n.deleteGroupTitle
          : l10n.leaveGroupTitle,
      body: end == GroupEnd.delete
          ? l10n.deleteGroupMessage
          : [
              if (isOwner) l10n.leaveOwnGroupMessage,
              group?.isPublic ?? true
                  ? l10n.leavePublicGroupMessage
                  : l10n.leavePrivateGroupMessage,
            ].join(' '),
      confirmLabel: end == GroupEnd.delete ? l10n.delete : l10n.leave,
      destructive: true,
    );
  }

  Future<void> _end(GroupEnd end) async {
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<GroupService>();
    if (!await _confirm(l10n, end) || !mounted || _ending != null) return;
    final under = Navigator.of(context).context;
    setState(() => _ending = end);
    try {
      var isGone = true;
      if (end == GroupEnd.leave) {
        isGone = await service.leaveGroup(widget.groupId);
      } else {
        await service.deleteGroup(widget.groupId);
      }
      if (mounted) closeGroupsPage(context);
      // leaving speaks for itself, a group that went with it does not
      if (isGone && under.mounted) {
        showAppMessage(under, l10n.groupDeleted);
      }
    } on Object {
      if (!mounted) return;
      showAppMessage(
        context,
        end == GroupEnd.delete
            ? l10n.failedToDeleteGroup
            : l10n.failedToLeaveGroup,
        isError: true,
      );
      _stay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (uid, group, membership) = (_uid, _group, _membership);
    final draft = _draft;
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
    if (draft == null ||
        group == null ||
        membership == null ||
        !_hasGroup ||
        !_hasMembership) {
      return _page(l10n, [
        SliverToBoxAdapter(
          child: ManageGroupSkeleton(known: widget.known, uid: uid),
        ),
      ]);
    }
    return SheetFocusBuilder(
      focus: _focus,
      builder: (_) => _manage(l10n, uid, group, membership, draft),
    );
  }

  Widget _manage(
    AppLocalizations l10n,
    String uid,
    Group group,
    GroupMembership membership,
    GroupDraft draft,
  ) {
    final isTyping = _focus.hidesChrome;
    final isAdmin = membership.isAdmin;
    final isOwner = group.createdBy == uid;
    final canEdit = isOwner || isAdmin && group.rules.adminsEdit;
    final isAlone = (_memberCount ?? group.memberCount) <= 1;
    final end = isOwner && isAlone ? GroupEnd.delete : GroupEnd.leave;
    return GroupsPage(
      title: l10n.manageGroup,
      actions: [
        if (canEdit && !isTyping)
          SaveGroupAction(draft: draft, onSave: _ending == null ? _save : null),
        if (isOwner && !isAlone && !isTyping)
          DeleteGroupAction(
            isDeleting: _ending == GroupEnd.delete,
            onDelete: _ending == null ? () => _end(GroupEnd.delete) : null,
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: GroupSettingsForm(
            key: ValueKey(uid),
            draft: draft,
            canEdit: canEdit,
            isOwner: isOwner,
            focus: _focus,
          ),
        ),
        // kept, so the list does not load again
        SliverOffstage(
          offstage: isTyping,
          sliver: GroupMembers(
            group: group,
            uid: uid,
            isAdmin: isAdmin,
            onInvite: group.mayInvite(isAdmin: isAdmin) && _ending == null
                ? () => _invite(group, isAdmin: isAdmin)
                : null,
            onCount: (count) => _update(() => _memberCount = count),
          ),
        ),
        SliverOffstage(
          offstage: isTyping,
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OtherGroupActions(isOff: _ending != null),
                EndGroupAction(
                  end: end,
                  isLoading: _ending == end,
                  onEnd: _ending == null ? () => _end(end) : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _invite(Group group, {required bool isAdmin}) => unawaited(
    showInviteSheet(
      context,
      groupId: group.id,
      canChange: isAdmin && !group.isPublic,
    ),
  );

  Widget _page(AppLocalizations l10n, List<Widget> slivers) =>
      GroupsPage(title: l10n.manageGroup, slivers: slivers);

  Widget _message(AppLocalizations l10n, String message) => _page(l10n, [
    SliverToBoxAdapter(child: NumerEmptyState(message: message)),
  ]);
}
