import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

enum ModuleSection { study, campus }

@immutable
class ModuleDescriptor {
  const ModuleDescriptor({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    IconData? selectedIcon,
    required this.section,
    required this.flagId,
    required this.builder,
    this.preview,
    this.isAnnounced = false,
    this.tabLabel,
    this.needsBaseUrl = false,
  }) : selectedIcon = selectedIcon ?? icon;

  final String id;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) subtitle;
  final IconData icon;
  final IconData selectedIcon;
  final ModuleSection section;
  final String flagId;
  final NumerModuleScaffold Function(BuildContext context) builder;

  // a drawing for its panel instead of the sample picture, until it was opened once
  final WidgetBuilder? preview;

  // campus names it as coming soon while its flag is off
  final bool isAnnounced;

  // a shorter name for the tab bar
  final String Function(AppLocalizations)? tabLabel;
  final bool needsBaseUrl;
}
