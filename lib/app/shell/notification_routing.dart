import 'dart:async';

import 'package:flutter/material.dart';

import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/app/shell/shell_tabs.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

const _tabRoutes = {
  routeTabHome: ShellDestination.home,
  routeTabHabits: ShellDestination.habits,
  routeTabStudy: ShellDestination.study,
  routeTabGroups: ShellDestination.groups,
  routeTabCampus: ShellDestination.campus,
};

// opens the screen of a tapped notification, false for a route the app lacks
bool routeNotification(
  BuildContext context,
  NotificationPayload payload, {
  required List<ShellTab> tabs,
  required void Function(ShellDestination) select,
  required List<ModuleDescriptor> visible,
  List<ModuleDescriptor> registry = moduleRegistry,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);

  void showTab(ShellDestination destination) {
    navigator.popUntil((route) => route.isFirst);
    final inBar = tabs.any((tab) => tab.destination == destination);
    select(inBar ? destination : ShellDestination.home);
  }

  final tab = _tabRoutes[payload.route];
  if (tab != null) {
    showTab(tab);
    return true;
  }

  final prefix = moduleRoute('');
  if (!payload.route.startsWith(prefix)) return false;
  final id = payload.route.substring(prefix.length);
  final module = visible.where((module) => module.id == id).firstOrNull;
  if (module == null) {
    showTab(_sectionTab(id, registry));
    return true;
  }
  final token = payload.args['eventToken'];
  final top = _topRoute(navigator);
  // events opened on another event, or on none, still has to show this one
  final shown =
      top?.name == payload.route &&
      (token == null || token.isEmpty || top?.arguments == token);
  if (shown) return true;

  navigator.popUntil((route) => route.isFirst);
  _open(context, module, token);
  return true;
}

// the groups tab with the group an invite led to
void showInvitedGroup(
  BuildContext context,
  InviteOutcome outcome,
  void Function(ShellDestination) select,
) {
  Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
  select(ShellDestination.groups);
  if (outcome == InviteOutcome.joined) showJoined(context);
}

void showJoined(BuildContext context) =>
    showAppMessage(context, AppLocalizations.of(context)!.joinedSuccessfully);

ShellDestination _sectionTab(String id, List<ModuleDescriptor> registry) {
  final module = registry.where((module) => module.id == id).firstOrNull;
  return switch (module?.section) {
    ModuleSection.study => ShellDestination.study,
    ModuleSection.campus => ShellDestination.campus,
    null => ShellDestination.home,
  };
}

// a predicate that accepts the first route reads it without popping anything
RouteSettings? _topRoute(NavigatorState navigator) {
  RouteSettings? settings;
  navigator.popUntil((route) {
    settings = route.settings;
    return true;
  });
  return settings;
}

void _open(BuildContext context, ModuleDescriptor module, String? eventToken) {
  if (module.id == eventsModule.id &&
      eventToken != null &&
      eventToken.isNotEmpty) {
    openEventByToken(context, eventToken);
    return;
  }
  unawaited(openModule(context, module));
}
