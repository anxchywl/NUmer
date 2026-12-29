import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/modules/module_tab.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/app/modules/open_upcoming.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/study/study.dart';

// what a module that stands in the bar was asked to show
typedef ModuleItem = ({String moduleId, String item});

enum ShellDestination { home, habits, study, groups, campus }

class ShellTab {
  // null for a module, which has no place of its own in the shell
  final ShellDestination? destination;
  final String? moduleId;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final WidgetBuilder builder;

  const ShellTab({
    this.destination,
    this.moduleId,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
  }) : assert((destination == null) != (moduleId == null));

  // the name it is remembered by in the settings
  String get id => destination?.name ?? '${TabOrder.modulePrefix}$moduleId';
}

const tabCatalog = TabCatalog(_choices);

List<TabChoice> _choices(BuildContext context) => [
  for (final tab in buildShellTabs(context, onSelect: (_) {}))
    TabChoice(
      id: tab.id,
      label: tab.label,
      icon: tab.icon,
      selectedIcon: tab.selectedIcon,
    ),
];

// the tabs of the bar, in the order chosen in the settings
List<ShellTab> chosenTabs(TabOrder order, List<ShellTab> available) {
  final byId = {for (final tab in available) tab.id: tab};
  return [for (final id in order.shown(byId.keys.toList())) byId[id]!];
}

// every tab the account can have
List<ShellTab> buildShellTabs(
  BuildContext context, {
  required void Function(ShellDestination) onSelect,
  ModuleOpener open = openModule,
  ModuleItem? moduleItem,
  List<ModuleDescriptor> registry = moduleRegistry,
}) {
  final l10n = AppLocalizations.of(context)!;
  final config = context.watch<AppConfigService>();
  final uid = context.watch<AuthController>().currentUser?.uid ?? '';
  List<ModuleDescriptor> modulesIn(ModuleSection section) =>
      visibleModules(section, config, uid, registry: registry);
  final studyModules = modulesIn(ModuleSection.study);
  final campusModules = modulesIn(ModuleSection.campus);
  final market = campusModules
      .where((module) => module.id == mutoModule.id)
      .firstOrNull;
  final openable = [...studyModules, ...campusModules];
  return <ShellTab>[
    ShellTab(
      destination: ShellDestination.home,
      label: l10n.home,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      builder: (_) => HomeScreen(
        actions: HomeActions(
          openStudy: () => onSelect(ShellDestination.study),
          openHabits: () => onSelect(ShellDestination.habits),
          openGroups: () => onSelect(ShellDestination.groups),
          openGpa: config.isModuleVisible(gpaFlag, uid)
              ? () => onSelect(ShellDestination.study)
              : null,
          openableModules: {for (final module in openable) module.id},
          openUpcoming: (context, item) =>
              openUpcomingItem(context, item, openable, open: open),
          openMarket: market == null
              ? null
              : (context, listingId) => open(context, market, item: listingId),
        ),
      ),
    ),
    ShellTab(
      destination: ShellDestination.habits,
      label: l10n.habitsNavLabel,
      icon: Icons.check_circle_outline,
      selectedIcon: Icons.check_circle,
      builder: (_) => const HabitsScreen(),
    ),
    ShellTab(
      destination: ShellDestination.study,
      label: l10n.navStudy,
      icon: Icons.school_outlined,
      selectedIcon: Icons.school,
      builder: (context) => StudyScreen(
        modules: studyModules,
        onOpenModule: (module) => open(context, module),
      ),
    ),
    // connections is built but intentionally hidden, add its ShellTab here to enable it
    ShellTab(
      destination: ShellDestination.groups,
      label: l10n.groups,
      icon: Icons.group_outlined,
      selectedIcon: Icons.group,
      builder: (_) => const GroupsScreen(),
    ),
    if (campusModules.isNotEmpty)
      ShellTab(
        destination: ShellDestination.campus,
        label: l10n.navCampus,
        icon: Icons.apartment_outlined,
        selectedIcon: Icons.apartment,
        builder: (context) => CampusScreen(
          modules: campusModules,
          soon: announcedModules(campusModules, registry: registry),
          onOpen: (module) => open(context, module),
        ),
      ),
    for (final module in campusModules)
      ShellTab(
        moduleId: module.id,
        label: (module.tabLabel ?? module.title)(l10n),
        icon: module.icon,
        selectedIcon: module.selectedIcon,
        builder: (_) => ModuleTab(
          key: ValueKey(uid),
          module: module,
          item: moduleItem?.moduleId == module.id ? moduleItem?.item : null,
        ),
      ),
  ];
}
