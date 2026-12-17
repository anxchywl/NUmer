import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'schedule_preview.dart';
import 'schedule_screen.dart';

const ModuleDescriptor scheduleModule = ModuleDescriptor(
  id: 'schedule',
  title: _title,
  subtitle: _subtitle,
  icon: Icons.calendar_view_week_outlined,
  selectedIcon: Icons.calendar_view_week,
  section: ModuleSection.campus,
  flagId: 'schedule',
  builder: _build,
  preview: buildSchedulePreview,
);

String _title(AppLocalizations l10n) => l10n.moduleScheduleTitle;

String _subtitle(AppLocalizations l10n) => l10n.moduleScheduleSubtitle;

NumerModuleScaffold _build(BuildContext context) => NumerModuleScaffold.bare(
  title: AppLocalizations.of(context)!.moduleScheduleTitle,
  body: const ScheduleScreen(),
);
