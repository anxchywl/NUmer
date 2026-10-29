import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'muto_module_body.dart';
import 'muto_preview.dart';

const ModuleDescriptor mutoModule = ModuleDescriptor(
  id: 'muto',
  title: mutoTitle,
  subtitle: mutoSubtitle,
  icon: Icons.storefront_outlined,
  selectedIcon: Icons.storefront,
  section: ModuleSection.campus,
  flagId: 'muto',
  needsBaseUrl: true,
  builder: buildMutoModule,
  preview: buildMutoPreview,
);

String mutoTitle(AppLocalizations l10n) => l10n.moduleMutoTitle;

String mutoSubtitle(AppLocalizations l10n) => l10n.moduleMutoSubtitle;

// the feature brings its header and the way back
NumerModuleScaffold buildMutoModule(
  BuildContext context, {
  String? initialListingId,
}) => NumerModuleScaffold.bare(
  title: AppLocalizations.of(context)!.moduleMutoTitle,
  body: MutoModuleBody(initialListingId: initialListingId),
);
