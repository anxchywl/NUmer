import 'package:flutter/material.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/l10n/app_localizations.dart';

enum TourStop {
  rings,
  week,
  streak,
  habits,
  study,
  groups,
  campus,
  events,
  muto,
  clavis,
  rooms,
  schedule,
  settings;

  bool get isModule => index >= events.index && index <= schedule.index;
  bool get isPushed => isModule || this == settings;
  bool get isHome => index <= streak.index;
  String get tab => switch (this) {
    rings || week || streak || settings => 'home',
    events || muto || clavis || rooms || schedule => 'campus',
    _ => name,
  };

  (String, String) words(
    AppLocalizations l10n,
    int beat, {
    required bool gpa,
  }) => switch (this) {
    rings => (l10n.tourRingsTitle, l10n.tourRingsBody),
    week => (l10n.tourWeekTitle, l10n.tourWeekBody),
    streak => (l10n.tourStreakTitle, l10n.tourStreakBody),
    habits => (
      l10n.habitsNavLabel,
      beat == 0 ? l10n.tourHabitsBody : l10n.tourHabitDone,
    ),
    study =>
      gpa
          ? (l10n.tourStudyTitle, l10n.tourStudyBody)
          : (l10n.navStudy, l10n.tourStudyWithoutGpa),
    groups => (l10n.groups, l10n.tourGroupsBody),
    campus => (l10n.navCampus, l10n.tourCampusBody),
    events => (l10n.moduleEventsTitle, l10n.tourEventsBody),
    muto => (l10n.moduleMutoTitle, l10n.tourMarketBody),
    clavis => (l10n.moduleClavisTitle, l10n.tourPianoBody),
    rooms => (l10n.moduleRoomsTitle, l10n.tourRoomsBody),
    schedule => (l10n.moduleScheduleTitle, l10n.tourScheduleBody),
    settings => (l10n.settingsTitle, l10n.tourSettingsBody),
  };
}

List<TourStop> tourStops(List<ModuleDescriptor> modules) => [
  for (final stop in TourStop.values)
    if (stop == TourStop.campus
        ? modules.isNotEmpty
        : !stop.isModule || modules.any((module) => module.id == stop.name))
      stop,
];

List<TabChoice> tourTabs(BuildContext context, bool hasCampus) {
  final l10n = AppLocalizations.of(context)!;
  return [
    TabChoice(
      id: 'home',
      label: l10n.home,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    TabChoice(
      id: 'habits',
      label: l10n.habitsNavLabel,
      icon: Icons.check_circle_outline,
      selectedIcon: Icons.check_circle,
    ),
    TabChoice(
      id: 'study',
      label: l10n.navStudy,
      icon: Icons.school_outlined,
      selectedIcon: Icons.school,
    ),
    TabChoice(
      id: 'groups',
      label: l10n.groups,
      icon: Icons.group_outlined,
      selectedIcon: Icons.group,
    ),
    if (hasCampus)
      TabChoice(
        id: 'campus',
        label: l10n.navCampus,
        icon: Icons.apartment_outlined,
        selectedIcon: Icons.apartment,
      ),
  ];
}
