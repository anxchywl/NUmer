import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

class CommunityRulesList extends StatelessWidget {
  const CommunityRulesList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final body = context.text.body;
    final rules = [
      l10n.communityRule1,
      l10n.communityRule2,
      l10n.communityRule3,
      l10n.communityRule4,
      l10n.communityRule5,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, rule) in rules.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: NumerSpace.md),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${material.formatDecimal(index + 1)}.', style: body),
                  const SizedBox(width: NumerSpace.sm),
                  Expanded(child: Text(rule, style: body)),
                ],
              ),
            ),
          ),
        Text(l10n.communityRulesFooter, style: body),
      ],
    );
  }
}
