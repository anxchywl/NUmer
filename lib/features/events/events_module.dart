import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'events_module_body.dart';
import 'events_telegram_menu.dart';

const ModuleDescriptor eventsModule = ModuleDescriptor(
  id: 'events',
  title: eventsTitle,
  subtitle: eventsSubtitle,
  icon: Icons.event_outlined,
  section: ModuleSection.campus,
  flagId: 'events',
  needsBaseUrl: true,
  builder: buildEventsModule,
);

String eventsTitle(AppLocalizations l10n) => l10n.moduleEventsTitle;

String eventsSubtitle(AppLocalizations l10n) => l10n.moduleEventsSubtitle;

NumerModuleScaffold buildEventsModule(
  BuildContext context, {
  String? initialEventToken,
}) => NumerModuleScaffold(
  title: eventsTitle(AppLocalizations.of(context)!),
  actions: const [EventsTelegramMenu()],
  body: EventsModuleBody(initialEventToken: initialEventToken),
);
