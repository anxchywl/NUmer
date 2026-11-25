import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'rooms_preview.dart';
import 'rooms_screen.dart';

const ModuleDescriptor roomsModule = ModuleDescriptor(
  id: 'rooms',
  title: _title,
  subtitle: _subtitle,
  icon: Icons.meeting_room_outlined,
  selectedIcon: Icons.meeting_room,
  section: ModuleSection.campus,
  flagId: 'rooms',
  builder: _build,
  preview: buildRoomsPreview,
);

String _title(AppLocalizations l10n) => l10n.moduleRoomsTitle;

String _subtitle(AppLocalizations l10n) => l10n.moduleRoomsSubtitle;

NumerModuleScaffold _build(BuildContext context) => NumerModuleScaffold.bare(
  title: AppLocalizations.of(context)!.moduleRoomsTitle,
  body: const RoomsScreen(),
);
