import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/group.dart';

class PublicGroupCard extends StatelessWidget {
  const PublicGroupCard({
    super.key,
    required this.group,
    this.isJoining = false,
    this.onJoin,
  });

  final Group group;
  final bool isJoining;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    return NumerBlock(
      children: [
        Padding(
          padding: const EdgeInsets.all(NumerSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title(context),
              const SizedBox(height: NumerSpace.xs),
              Text(
                group.description.isEmpty
                    ? AppLocalizations.of(context)!.noDescription
                    : group.description,
                style: context.text.meta,
              ),
              const SizedBox(height: NumerSpace.md),
              _footer(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _title(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(group.name, style: context.text.rowTitle)),
        Icon(
          group.isPublic ? Icons.public : Icons.lock_outline,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }

  Widget _footer(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.membersCount(group.memberCount),
            style: context.text.meta,
          ),
        ),
        if (onJoin != null) ...[
          const SizedBox(width: NumerSpace.md),
          // tonal keeps create group the one filled button of the screen
          FilledButton.tonal(
            onPressed: isJoining ? null : onJoin,
            child: NumerButtonChild(
              label: l10n.joinGroup,
              loading: isJoining,
              loadingHint: l10n.loadingHint,
            ),
          ),
        ],
      ],
    );
  }
}
