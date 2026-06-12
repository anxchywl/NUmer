import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/groups/models/group.dart';
import 'package:numer_app/features/auth/data/auth_service.dart';
import 'package:numer_app/features/groups/data/group_service.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/features/groups/widgets/group_complaint_footer.dart';
import 'package:numer_app/features/groups/widgets/group_leaderboard.dart';
import 'package:numer_app/features/groups/widgets/groups_status_view.dart';
import 'package:numer_app/features/groups/widgets/join_error_text.dart';
import 'package:numer_app/features/groups/widgets/join_private_group_dialog.dart';
import 'package:numer_app/features/groups/widgets/public_groups_sliver.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/tip_icon.dart';
import 'package:numer_app/features/groups/screens/create_group_screen.dart';
import 'package:numer_app/features/groups/screens/manage_group_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final Set<String> _joining = <String>{};
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  Timer? _searchDebounce;
  String? _userId;
  Stream<List<GroupMembership>>? _membershipsStream;
  late Stream<List<Group>> _groupsStream;

  @override
  void initState() {
    super.initState();
    _groupsStream = _watchGroups(_searchQuery);
  }

  // runs after initState and again if the signed in user changes
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userId = Provider.of<AuthController>(context).currentUser?.uid;
    if (userId == _userId) return;
    _userId = userId;
    _membershipsStream = userId == null
        ? null
        : context.read<GroupService>().watchUserMemberships(userId);
  }

  Stream<List<Group>> _watchGroups(String query) {
    final groupService = context.read<GroupService>();
    return query.isEmpty
        ? groupService.watchPublicGroups()
        : groupService.searchGroups(query);
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      final query = value.trim();
      if (query == _searchQuery) return;
      setState(() {
        _searchQuery = query;
        _groupsStream = _watchGroups(query);
      });
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final currentUser = auth.currentUser;

    if (currentUser == null) {
      return Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(title: Text(AppLocalizations.of(context)!.groups)),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(AppLocalizations.of(context)!.signInPrompt),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: StreamBuilder<List<GroupMembership>>(
        stream: _membershipsStream,
        builder: (context, membershipSnap) {
          if (membershipSnap.hasError) {
            return GroupsStatusView.error(membershipSnap.error!);
          }

          if (membershipSnap.connectionState == ConnectionState.waiting &&
              !membershipSnap.hasData) {
            return const GroupsStatusView.loading();
          }

          final memberships = membershipSnap.data ?? const <GroupMembership>[];
          final hasMemberships = memberships.isNotEmpty;
          final showSearchSection = !hasMemberships;

          return CustomScrollView(
            slivers: [
              ShellHeader(
                title: Text(
                  hasMemberships
                      ? AppLocalizations.of(context)!.yourGroup
                      : AppLocalizations.of(context)!.groups,
                  style: context.text.screenTitle,
                ),
                actions: [
                  if (hasMemberships)
                    TipIcon(
                      title: AppLocalizations.of(context)!.tip,
                      message: AppLocalizations.of(
                        context,
                      )!.leaderboardHintMessage,
                    ),
                ],
              ),
              SliverToBoxAdapter(
                child: _MembershipSection(
                  memberships: memberships,
                  currentUserId: currentUser.uid,
                  onCreateGroup: () => _openCreateGroup(context),
                ),
              ),
              if (showSearchSection) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(
                          context,
                        )!.findPublicGroupHint,
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      _searchQuery.isEmpty
                          ? AppLocalizations.of(context)!.publicGroups
                          : AppLocalizations.of(context)!.searchResults,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                PublicGroupsSliver(
                  groups: _groupsStream,
                  searching: _searchQuery.isNotEmpty,
                  joining: _joining,
                  joinedIds: {for (final m in memberships) m.groupId},
                  onJoin: _handleJoinGroup,
                  onRetry: () => setState(() {
                    _groupsStream = _watchGroups(_searchQuery);
                  }),
                ),
              ],
              const SliverToBoxAdapter(child: GroupComplaintFooter()),
            ],
          );
        },
      ),
    );
  }

  Future<void> _handleJoinGroup(Group group) async {
    if (_joining.contains(group.id)) return;

    if (group.isPublic) {
      setState(() => _joining.add(group.id));
      try {
        await context.read<GroupService>().joinGroup(group.id);
        if (!mounted) return;
        showAppMessage(
          context,
          AppLocalizations.of(context)!.joinedSuccessfully,
        );
      } catch (error) {
        if (!mounted) return;
        showAppMessage(
          context,
          joinErrorText(AppLocalizations.of(context)!, error),
          isError: true,
        );
      } finally {
        if (mounted) setState(() => _joining.remove(group.id));
      }
    } else {
      await showDialog(
        context: context,
        builder: (_) => JoinPrivateGroupDialog(
          groupName: group.name,
          onJoin: (code) => _joinPrivateGroup(group.id, code),
        ),
      );
    }
  }

  Future<void> _joinPrivateGroup(String groupId, String code) async {
    setState(() => _joining.add(groupId));
    try {
      await context.read<GroupService>().joinPrivateGroup(groupId, code);
      if (!mounted) return;
      showAppMessage(
        context,
        AppLocalizations.of(context)!.joinedPrivateSuccessfully,
      );
    } catch (error) {
      if (!mounted) return;
      showAppMessage(
        context,
        joinErrorText(AppLocalizations.of(context)!, error),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _joining.remove(groupId));
      }
    }
  }

  void _openCreateGroup(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CreateGroupScreen()));
  }
}

class _MembershipSection extends StatelessWidget {
  const _MembershipSection({
    required this.memberships,
    required this.currentUserId,
    required this.onCreateGroup,
  });

  final List<GroupMembership> memberships;
  final String currentUserId;
  final VoidCallback onCreateGroup;

  @override
  Widget build(BuildContext context) {
    if (memberships.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      return NumerEmptyState(
        message: l10n.groupsEmpty,
        actionLabel: l10n.createGroup,
        onAction: onCreateGroup,
        primaryAction: true,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        ...memberships.map(
          (membership) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _MembershipCard(
                  membership: membership,
                  currentUserId: currentUserId,
                ),
              ),
              const SizedBox(height: 24),
              GroupLeaderboard(
                groupId: membership.groupId,
                currentUserId: currentUserId,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class _MembershipCard extends StatelessWidget {
  const _MembershipCard({
    required this.membership,
    required this.currentUserId,
  });

  final GroupMembership membership;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    final service = context.read<GroupService>();
    return StreamBuilder<Group?>(
      stream: service.watchGroup(membership.groupId),
      builder: (context, snapshot) {
        final group = snapshot.data;
        if (group == null) {
          return const SizedBox.shrink();
        }

        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            leading: Icon(
              group.isPublic ? Icons.groups_outlined : Icons.lock_outline,
              color: theme.colorScheme.primary,
            ),
            title: Text(
              group.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              group.createdBy == currentUserId
                  ? AppLocalizations.of(context)!.owner
                  : (membership.isAdmin
                        ? AppLocalizations.of(context)!.administrator
                        : AppLocalizations.of(context)!.memberLabel),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: AppLocalizations.of(context)!.groupSettings,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ManageGroupScreen(groupId: group.id),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
