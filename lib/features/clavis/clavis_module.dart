import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'clavis_module_body.dart';
import 'clavis_preview.dart';

const ModuleDescriptor clavisModule = ModuleDescriptor(
  id: 'clavis',
  title: clavisTitle,
  subtitle: clavisSubtitle,
  icon: Icons.piano_outlined,
  selectedIcon: Icons.piano,
  section: ModuleSection.campus,
  flagId: 'clavis',
  needsBaseUrl: true,
  builder: buildClavisModule,
  preview: buildClavisPreview,
  tabLabel: _tabLabel,
);

String clavisTitle(AppLocalizations l10n) => l10n.moduleClavisTitle;

String clavisSubtitle(AppLocalizations l10n) => l10n.moduleClavisSubtitle;

// the feature brings its header and the way back
NumerModuleScaffold buildClavisModule(BuildContext context) =>
    NumerModuleScaffold.bare(
      title: AppLocalizations.of(context)!.moduleClavisTitle,
      body: const ClavisModuleBody(),
    );

String _tabLabel(AppLocalizations l10n) => l10n.clavisTabLabel;
