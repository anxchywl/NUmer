import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'community_rules_screen.dart';
import 'muto_module_body.dart';

const ModuleDescriptor mutoModule = ModuleDescriptor(
  id: 'muto',
  title: mutoTitle,
  subtitle: mutoSubtitle,
  icon: Icons.storefront_outlined,
  section: ModuleSection.campus,
  flagId: 'muto',
  needsBaseUrl: true,
  builder: buildMutoModule,
);

String mutoTitle(AppLocalizations l10n) => l10n.moduleMutoTitle;

String mutoSubtitle(AppLocalizations l10n) => l10n.moduleMutoSubtitle;

NumerModuleScaffold buildMutoModule(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return NumerModuleScaffold(
    title: l10n.moduleMutoTitle,
    actions: [
      MenuAnchor(
        menuChildren: [
          MenuItemButton(
            onPressed: () => Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(
                builder: (_) => const CommunityRulesScreen(askToAccept: false),
              ),
            ),
            child: Text(l10n.mutoCommunityRules),
          ),
        ],
        builder: (context, menu, child) => IconButton(
          icon: const Icon(Icons.more_vert),
          tooltip: l10n.moduleMenu,
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        ),
      ),
    ],
    body: const MutoModuleBody(),
  );
}
