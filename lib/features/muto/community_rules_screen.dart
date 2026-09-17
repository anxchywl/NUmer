import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/scroll_page.dart';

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

    return ScrollPage(
      title: Text(l10n.communityRulesTitle),
      slivers: [
        SliverSafeArea(
          top: false,
          bottom: !askToAccept,
          minimum: const EdgeInsets.all(NumerSpace.lg),
          sliver: SliverList.list(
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
      ],
      bottomBar: askToAccept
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
