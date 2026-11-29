import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

class CommunityRulesScreen extends StatelessWidget {
  const CommunityRulesScreen({super.key, required this.askToAccept});

  final bool askToAccept;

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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.communityRulesTitle)),
      body: SafeArea(
        top: false,
        bottom: !askToAccept,
        child: ListView(
          padding: const EdgeInsets.all(NumerSpace.lg),
          children: [
            for (final (index, rule) in rules.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: NumerSpace.md),
                child: MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${material.formatDecimal(index + 1)}.',
                        style: body,
                      ),
                      const SizedBox(width: NumerSpace.sm),
                      Expanded(child: Text(rule, style: body)),
                    ],
                  ),
                ),
              ),
            Text(l10n.communityRulesFooter, style: body),
          ],
        ),
      ),
      bottomNavigationBar: askToAccept
          ? SafeArea(
              top: false,
              minimum: const EdgeInsets.all(NumerSpace.lg),
              child: FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.communityRulesAccept),
              ),
            )
          : null,
    );
  }
}
