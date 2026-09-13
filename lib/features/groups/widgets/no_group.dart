import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import 'create_group_sheet.dart';
import 'find_group_sheet.dart';
import 'group_button.dart';

const _first = 100.0;
const _other = 80.0;
const _placeGap = 27.0;

// strangers stand on the places of the leaderboard until there is a group
class NoGroup extends StatelessWidget {
  const NoGroup({super.key});

  void _open(BuildContext context, Future<void> Function(BuildContext) show) {
    // a second tap while the sheet comes up
    if (ModalRoute.isCurrentOf(context) == false) return;
    unawaited(show(context));
  }

  // the keyboard of a sheet above shortens the page, this stays where it is
  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final keyboard = MediaQueryData.fromView(View.of(context)).viewInsets;
      final room =
          constraints.viewportMainAxisExtent -
          constraints.precedingScrollExtent +
          keyboard.bottom;
      return SliverToBoxAdapter(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: max(0, room)),
          child: _content(context),
        ),
      );
    },
  );

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final [second, first, third] = companyOfThisStart;
    return Padding(
      padding: EdgeInsets.only(bottom: tabBarClearance(context)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: _placeGap,
                children: [
                  _place(second, _other),
                  _place(first, _first),
                  _place(third, _other),
                ],
              ),
            ),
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
    );
  }

  Widget _place(int avatar, double size) =>
      UniversalAvatar(avatarIndex: avatar, size: size, isLive: true);
}
