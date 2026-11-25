import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'group_skeleton.dart';

// the room of one group on the tab
const groupSectionPadding = EdgeInsets.fromLTRB(18, NumerSpace.sm, 18, 20);

// keeps the way into settings while memberships are loading or failed
class GroupsStatusView extends StatelessWidget {
  const GroupsStatusView.loading({super.key}) : onRetry = null;

  const GroupsStatusView.error({super.key, required VoidCallback this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CustomScrollView(
      slivers: [
        ShellHeader(title: Text(l10n.groups)),
        SliverToBoxAdapter(
          child: switch (onRetry) {
            null => const Padding(
              padding: groupSectionPadding,
              child: GroupSkeleton(),
            ),
            final onRetry => NumerErrorState(
              message: l10n.groupsLoadError,
              retryLabel: l10n.retry,
              onRetry: onRetry,
            ),
          },
        ),
      ],
    );
  }
}
