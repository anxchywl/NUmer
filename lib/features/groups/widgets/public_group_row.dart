import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/group.dart';
import 'group_button.dart';

const _height = 72.0;
const _joinWidth = 40.0;

class PublicGroupRow extends StatelessWidget {
  const PublicGroupRow({
    super.key,
    required this.group,
    required this.isJoining,
    this.isJoined = false,
    required this.onJoin,
  });

  final Group group;
  final bool isJoining;
  final bool isJoined;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final members = l10n.membersCount(group.memberCount);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _height),
      child: Row(
        spacing: NumerSpace.md,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(group.name, style: context.text.heading),
                Text(members, style: context.text.label),
                if (group.description.isNotEmpty)
                  Text(group.description, style: context.text.label),
              ],
            ),
          ),
          GroupTextButton(
            label: l10n.join,
            semanticLabel: '${l10n.joinGroup}, ${group.name}',
            isLoading: isJoining,
            isDone: isJoined,
            onTap: onJoin,
          ),
        ],
      ),
    );
  }
}

class PublicGroupRowSkeleton extends StatelessWidget {
  const PublicGroupRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _height),
    child: Row(
      spacing: NumerSpace.md,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NumerSkeletonLine(context.text.heading, share: 0.55),
              NumerSkeletonLine(context.text.label, share: 0.3),
              NumerSkeletonLine(context.text.label, share: 0.8),
            ],
          ),
        ),
        NumerSkeletonLine(context.text.itemStrong, width: _joinWidth),
      ],
    ),
  );
}
