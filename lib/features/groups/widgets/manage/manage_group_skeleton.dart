import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../../models/group.dart';
import '../form/visibility_label.dart';
import '../user_profile_tile.dart';

const _heading = 48.0;
const _mostMembers = 6;

// the settings and the members of a group before they are read
class ManageGroupSkeleton extends StatelessWidget {
  const ManageGroupSkeleton({
    super.key,
    required this.known,
    required this.uid,
  });

  final Group? known;
  final String uid;

  // only the owner sees what the others may do
  int get _rules => switch (known) {
    final group? when group.createdBy == uid => group.isPublic ? 2 : 3,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NumerFormLabel(l10n.groupName),
            const NumerSkeletonShape(child: NumerSkeletonField()),
            const SizedBox(height: NumerSpace.xl),
            NumerFormLabel(l10n.description),
            const NumerSkeletonShape(child: NumerSkeletonField(lines: 2)),
            const SizedBox(height: NumerSpace.xl),
            NumerFormLabel(l10n.settingsTitle),
            NumerModeSwitch(
              labels: [
                for (final visibility in GroupVisibility.values)
                  visibilityLabel(l10n, visibility),
              ],
              selected: known?.visibility.index ?? -1,
              onSelect: (_) {},
            ),
            if (_rules > 0) ...[
              const SizedBox(height: NumerSpace.lg),
              for (var i = 0; i < _rules; i++)
                const NumerSkeletonShape(child: NumerSkeletonSwitch()),
            ],
            const SizedBox(height: NumerSpace.xl),
            SizedBox(
              height: _heading,
              child: Padding(
                padding: const EdgeInsets.only(top: NumerSpace.sm),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: NumerFormLabel(l10n.membersTitle),
                ),
              ),
            ),
            for (var i = 0; i < _members; i++) const MemberTileSkeleton(),
          ],
        ),
      ),
    );
  }

  int get _members => (known?.memberCount ?? 3).clamp(1, _mostMembers);
}
