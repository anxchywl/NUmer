import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import 'create_group_sheet.dart';
import 'find_group_sheet.dart';
import 'group_button.dart';

const _first = 100.0;
const _other = 80.0;
const _placeGap = 27.0;

// the places of a leaderboard nobody stands on yet
class NoGroup extends StatelessWidget {
  const NoGroup({super.key});

  void _open(BuildContext context, Future<void> Function(BuildContext) show) {
    // a second tap while the sheet comes up
    if (ModalRoute.isCurrentOf(context) == false) return;
    unawaited(show(context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: tabBarClearance(context)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: _placeGap,
                children: [_Place(_other), _Place(_first), _Place(_other)],
              ),
            ),
            const SizedBox(height: NumerSpace.xxl),
            Text(
              l10n.groupsEmpty,
              textAlign: TextAlign.center,
              style: context.text.heading,
            ),
            const SizedBox(height: NumerSpace.xxl),
            GroupButton(
              label: l10n.createGroup,
              onTap: () => _open(context, showCreateGroupSheet),
            ),
            const SizedBox(height: NumerSpace.sm),
            Center(
              child: GroupTextButton(
                label: l10n.findPublicGroupHint,
                onTap: () => _open(context, showFindGroupSheet),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place(this.size);

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: BoxShape.circle,
    ),
  );
}
