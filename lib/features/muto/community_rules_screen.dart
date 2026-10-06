import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'community_rules_list.dart';

// asks to accept, the settings show the same rules to read again
class CommunityRulesScreen extends StatelessWidget {
  const CommunityRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerScrollPage(
      title: Text(l10n.communityRulesTitle),
      slivers: const [
        SliverSafeArea(
          top: false,
          bottom: false,
          minimum: EdgeInsets.all(NumerSpace.lg),
          sliver: SliverToBoxAdapter(child: CommunityRulesList()),
        ),
      ],
      bottomBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.all(NumerSpace.lg),
        child: FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.communityRulesAccept),
        ),
      ),
    );
  }
}
