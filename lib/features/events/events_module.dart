import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'events_module_body.dart';
import 'events_preview.dart';

const ModuleDescriptor eventsModule = ModuleDescriptor(
  id: 'events',
  title: eventsTitle,
  subtitle: eventsSubtitle,
  icon: Icons.event_outlined,
  selectedIcon: Icons.event,
  section: ModuleSection.campus,
  flagId: 'events',
  needsBaseUrl: true,
  builder: buildEventsModule,
  preview: buildEventsPreview,
);

String eventsTitle(AppLocalizations l10n) => l10n.moduleEventsTitle;

String eventsSubtitle(AppLocalizations l10n) => l10n.moduleEventsSubtitle;

// the feature brings its header and the way back
NumerModuleScaffold buildEventsModule(
  BuildContext context, {
  String? initialEventToken,
}) => NumerModuleScaffold.bare(
  title: eventsTitle(AppLocalizations.of(context)!),
  body: EventsModuleBody(initialEventToken: initialEventToken),
);
