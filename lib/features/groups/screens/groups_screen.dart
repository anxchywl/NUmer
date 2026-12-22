import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tour_mark.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import '../data/group_service.dart';
import '../models/group.dart';
import '../widgets/group_arrival.dart';
import '../widgets/group_section.dart';
import '../widgets/group_skeleton.dart';
import '../widgets/groups_status_view.dart';
import '../widgets/no_group.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  String? _uid;
  bool _isSample = false;
  // null while nothing is stored and the server has not answered
  Stream<List<GroupMembership>?>? _memberships;

  // runs after initState and again if the signed in user changes
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isSample = TourMarkScope.maybeOf(context) != null;
    final uid = Provider.of<AuthController>(context).currentUser?.uid;
    if (uid == _uid) return;
    _uid = uid;
    _watch();
  }

  // of the last answer, null before the first one
  Set<String>? _known;
  String? _newId;

  void _watch() {
    final uid = _uid;
    _known = _newId = null;
    _memberships = uid == null
        ? null
        : context.read<GroupService>().watchKnownMemberships(uid).map(_note);
  }

  List<GroupMembership>? _note(List<GroupMembership>? memberships) {
    if (memberships == null) return null;
    final first = memberships.firstOrNull?.groupId;
    final known = _known;
    final isNew = known == null
        ? !_isSample && LatestJoin.instance.take()
        : !known.contains(first);
    if (first != null && isNew) _newId = first;
    _known = {for (final membership in memberships) membership.groupId};
    return memberships;
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    return Scaffold(
      body: uid == null
          ? _page([
              SliverToBoxAdapter(
                child: NumerEmptyState(
                  message: AppLocalizations.of(context)!.signInPrompt,
                ),
              ),
            ])
          : StreamBuilder<List<GroupMembership>?>(
              // another account starts from nothing
              key: ValueKey(uid),
              stream: _memberships,
              builder: (_, snapshot) =>
                  GroupsPageSwitch(child: _content(uid, snapshot)),
            ),
    );
  }

  Widget _content(String uid, AsyncSnapshot<List<GroupMembership>?> snapshot) {
    if (snapshot.hasError) {
      return GroupsStatusView.error(
        key: const ValueKey('error'),
        onRetry: () => setState(_watch),
      );
    }
    final memberships = snapshot.data;
    if (memberships == null) {
      return const GroupsStatusView.loading(key: ValueKey('loading'));
    }
    if (memberships.isEmpty) {
      return _page(
        const [NoGroup()],
        key: const ValueKey('none'),
        hasClearance: false,
      );
    }
    // the newest group names the tab, any other one names itself below
    final first = memberships.first;
    return GroupArrival(
      key: ValueKey(first.groupId),
      isNew: first.groupId == _newId,
      child: _group(uid, first, memberships),
    );
  }

  Widget _group(
    String uid,
    GroupMembership first,
    List<GroupMembership> memberships,
  ) => GroupBuilder(
    groupId: first.groupId,
    builder: (context, snapshot, retry) {
      final group = snapshot.data;
      return _page(
        [
          _section(GroupBody(group: snapshot, uid: uid, onRetry: retry)),
          for (final other in memberships.skip(1)) _other(uid, other),
        ],
        title: group == null
            ? null
            : ArrivalPiece(order: 0, child: GroupTitle(group: group)),
        actions: [
          if (group != null && group.mayInvite(isAdmin: first.isAdmin))
            GroupInviteAction(group: group, isAdmin: first.isAdmin),
        ],
      );
    },
  );

  Widget _section(Widget child, {Key? key}) => SliverToBoxAdapter(
    key: key,
    child: Padding(
      padding: groupSectionPadding.copyWith(left: 0, right: 0),
      child: child,
    ),
  );

  Widget _other(String uid, GroupMembership membership) => _section(
    key: ValueKey(membership.groupId),
    GroupBuilder(
      groupId: membership.groupId,
      builder: (context, snapshot, retry) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (snapshot.connectionState == ConnectionState.waiting)
            const GroupTitleSkeleton()
          else if (snapshot.data case final group?)
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: DefaultTextStyle.merge(
                      style: context.text.heading,
                      child: GroupTitle(group: group),
                    ),
                  ),
                ),
                if (group.mayInvite(isAdmin: membership.isAdmin))
                  GroupInviteAction(group: group, isAdmin: membership.isAdmin),
              ],
            ),
          GroupBody(group: snapshot, uid: uid, onRetry: retry),
        ],
      ),
    ),
  );

  Widget _page(
    List<Widget> slivers, {
    Key? key,
    Widget? title,
    List<Widget> actions = const [],
    // false for a sliver that brings its own
    bool hasClearance = true,
  }) => CustomScrollView(
    key: key,
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    slivers: [
      ShellHeader(
        title: title ?? Text(AppLocalizations.of(context)!.groups),
        actions: actions,
      ),
      for (final sliver in slivers)
        SliverPadding(
          key: sliver.key,
          padding: EdgeInsets.symmetric(horizontal: groupSectionPadding.left),
          sliver: sliver,
        ),
      if (hasClearance)
        SliverToBoxAdapter(child: SizedBox(height: tabBarClearance(context))),
    ],
  );
}
