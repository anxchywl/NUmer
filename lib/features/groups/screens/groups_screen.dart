import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import '../data/group_service.dart';
import '../models/group.dart';
import '../widgets/find_group.dart';
import '../widgets/group_section.dart';
import '../widgets/groups_status_view.dart';

const _sidePadding = 18.0;

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  String? _uid;
  // null while nothing is stored and the server has not answered
  Stream<List<GroupMembership>?>? _memberships;

  // runs after initState and again if the signed in user changes
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = Provider.of<AuthController>(context).currentUser?.uid;
    if (uid == _uid) return;
    _uid = uid;
    _watch();
  }

  void _watch() {
    final uid = _uid;
    _memberships = uid == null
        ? null
        : context.read<GroupService>().watchKnownMemberships(uid);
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
              builder: (_, snapshot) => _content(uid, snapshot),
            ),
    );
  }

  Widget _content(String uid, AsyncSnapshot<List<GroupMembership>?> snapshot) {
    if (snapshot.hasError) {
      return GroupsStatusView.error(onRetry: () => setState(_watch));
    }
    final memberships = snapshot.data;
    if (memberships == null) return const GroupsStatusView.loading();
    if (memberships.isEmpty) return _page(const [FindGroup()]);
    // the newest group names the tab, any other one names itself below
    final first = memberships.first;
    return GroupBuilder(
      key: ValueKey(first.groupId),
      groupId: first.groupId,
      builder: (context, snapshot, retry) {
        final group = snapshot.data;
        final body = GroupBody(group: snapshot, uid: uid, onRetry: retry);
        return _page(
          [
            if (memberships.length == 1) _onlySection(body) else _section(body),
            for (final other in memberships.skip(1)) _other(uid, other),
          ],
          title: group == null ? null : GroupTitle(group: group),
          actions: [
            if (group != null && GroupInviteAction.isAllowed(first, group))
              GroupInviteAction(group: group),
          ],
        );
      },
    );
  }

  Widget _section(Widget child, {Key? key}) =>
      SliverToBoxAdapter(key: key, child: _padded(child));

  // at least as tall as the page, so a small board stands in the middle
  Widget _onlySection(Widget child) {
    final below = tabBarClearance(context);
    final section = _padded(child);
    return SliverLayoutBuilder(
      builder: (context, page) => SliverToBoxAdapter(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: max(
              0,
              page.viewportMainAxisExtent - page.precedingScrollExtent - below,
            ),
          ),
          child: section,
        ),
      ),
    );
  }

  Widget _padded(Widget child) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.sm, bottom: 20),
    child: child,
  );

  Widget _other(String uid, GroupMembership membership) => _section(
    key: ValueKey(membership.groupId),
    GroupBuilder(
      groupId: membership.groupId,
      builder: (context, snapshot, retry) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (snapshot.data case final group?)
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
                if (GroupInviteAction.isAllowed(membership, group))
                  GroupInviteAction(group: group),
              ],
            ),
          GroupBody(group: snapshot, uid: uid, onRetry: retry),
        ],
      ),
    ),
  );

  Widget _page(
    List<Widget> slivers, {
    Widget? title,
    List<Widget> actions = const [],
  }) => CustomScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    slivers: [
      ShellHeader(
        title: title ?? Text(AppLocalizations.of(context)!.groups),
        actions: actions,
      ),
      for (final sliver in slivers)
        SliverPadding(
          key: sliver.key,
          padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
          sliver: sliver,
        ),
      SliverToBoxAdapter(child: SizedBox(height: tabBarClearance(context))),
    ],
  );
}
