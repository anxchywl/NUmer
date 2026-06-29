import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../home_widget_labels.dart';
import 'home_grid_controller.dart';

// says out loud what a sighted user sees happen
void announceHomeEvent(
  BuildContext context,
  HomeGridController controller,
  HomeGridEvent event,
) {
  final tile = event.tile;
  if (tile == null) return;
  final l10n = AppLocalizations.of(context)!;
  final name = homeWidgetName(l10n, tile.kind);
  final message = switch (event.change) {
    HomeGridChange.added => l10n.homeWidgetAdded(name),
    HomeGridChange.removed => l10n.homeWidgetRemoved(name),
    HomeGridChange.resized => '$name, ${homeSizeName(l10n, tile.size)}',
    HomeGridChange.moved || HomeGridChange.dropped => l10n.homeWidgetPosition(
      name,
      controller.tiles.indexOf(tile) + 1,
      controller.tiles.length,
    ),
    HomeGridChange.lifted || HomeGridChange.editing => null,
  };
  if (message == null) return;
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
  );
}
