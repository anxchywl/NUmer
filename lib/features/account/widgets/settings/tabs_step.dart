import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_step.dart';
import 'tab_board.dart';

class TabsStep extends StatelessWidget {
  const TabsStep({super.key});

  @override
  Widget build(BuildContext context) {
    final order = context.watch<TabOrder>();
    final tabs = {
      for (final tab in context.read<TabCatalog>().of(context)) tab.id: tab,
    };
    final available = tabs.keys.toList();
    final shown = order.shown(available);
    return SettingsStepBody(
      title: AppLocalizations.of(context)!.tabsTitle,
      children: [
        TabBoard(
          tabs: tabs,
          shown: shown,
          hidden: [
            for (final id in order.arranged(available))
              if (!shown.contains(id)) id,
          ],
          onChanged: order.set,
        ),
      ],
    );
  }
}
