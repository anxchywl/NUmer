import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/group.dart';
import 'public_group_card.dart';

class PublicGroupsSliver extends StatelessWidget {
  const PublicGroupsSliver({
    super.key,
    required this.groups,
    required this.searching,
    required this.joining,
    required this.joinedIds,
    required this.onJoin,
    required this.onRetry,
  });

  final Stream<List<Group>> groups;
  final bool searching;
  final Set<String> joining;
  final Set<String> joinedIds;
  final ValueChanged<Group> onJoin;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Group>>(
      stream: groups,
      builder: (context, snapshot) {
        final l10n = AppLocalizations.of(context)!;
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: NumerErrorState(
              message: l10n.groupsLoadError,
              retryLabel: l10n.retry,
              onRetry: onRetry,
            ),
          );
        }

        final found = snapshot.data;
        if (found == null) {
          return const SliverToBoxAdapter(child: NumerSkeleton());
        }
        if (found.isEmpty) {
          return SliverToBoxAdapter(
            child: NumerEmptyState(
              message: searching
                  ? l10n.noSearchResults
                  : l10n.publicGroupsEmpty,
            ),
          );
        }
        return _list(found);
      },
    );
  }

  Widget _list(List<Group> found) {
    return SliverList.builder(
      itemCount: found.length,
      itemBuilder: (context, index) {
        final group = found[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: NumerSpace.md),
          child: PublicGroupCard(
            group: group,
            isJoining: joining.contains(group.id),
            onJoin: joinedIds.contains(group.id) ? null : () => onJoin(group),
          ),
        );
      },
    );
  }
}
