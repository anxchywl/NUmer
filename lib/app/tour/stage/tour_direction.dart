import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:piano_room_feature/piano_room_feature.dart';

import '../tour_stop.dart';
import 'sample_state.dart';
import 'tour_stage.dart';

class TourCue {
  const TourCue(
    this.target, {
    this.press = false,
    this.scroll = false,
    this.covers = false,
    this.radius = 22,
  });

  final BuildContext? target;
  final bool press;
  final bool scroll;

  // the press opens a sheet over what is shown
  final bool covers;
  final double radius;
}

TourCue tourCue(TourStageState stage, TourStop stop, int beat) {
  final words = AppLocalizations.of(stage.context)!;
  BuildContext? find(bool Function(Widget) matches, {bool visible = false}) {
    final bounds = stage.viewport;
    final shown = stage
        .find(matches)
        .where(
          (context) =>
              !visible ||
              (bounds?.contains(
                    stage.bounds(context)?.center ?? const Offset(-1, -1),
                  ) ??
                  false),
        );
    return shown.firstOrNull;
  }

  BuildContext? text(String value) =>
      find((widget) => widget is Text && widget.data == value);
  // the whole row around a word, as wide as most of the screen
  BuildContext? row(String value) {
    final word = text(value);
    final wide = (stage.viewport?.width ?? 0) * 0.7;
    BuildContext? found;
    word?.visitAncestorElements((element) {
      if ((stage.bounds(element)?.width ?? 0) < wide) return true;
      found = element;
      return false;
    });
    return found ?? word;
  }

  BuildContext? key(Object value) => find(
    (widget) =>
        widget.key is ValueKey && (widget.key as ValueKey).value == value,
  );
  BuildContext? icon(IconData data) =>
      find((widget) => widget is Icon && widget.icon == data, visible: true);
  BuildContext? tip(String value) => find(
    (widget) =>
        widget is NumerIconAction && widget.tooltip == value ||
        widget is NumerSheetBarAction && widget.tooltip == value ||
        widget is Tooltip && widget.message == value,
  );
  BuildContext? swatch(String label) => find(
    (widget) => widget is NumerPressable && widget.semanticLabel == label,
  );

  return switch (stop) {
    TourStop.rings => TourCue(
      stage.mark(beat == 0 ? 'home-habits' : 'home-today'),
    ),
    TourStop.week => TourCue(
      // plans have no tile without events and the piano room
      (beat == 0 ? stage.mark('home-upcoming') : null) ??
          stage.mark('home-week'),
      scroll: true,
    ),
    TourStop.streak => TourCue(
      stage.mark('home-avatar'),
      scroll: true,
      radius: 28,
    ),
    TourStop.habits => TourCue(
      stage.mark('habit-$tourHabitId'),
      press: beat == 0,
      scroll: true,
      radius: 24,
    ),
    TourStop.study => TourCue(
      // the figure is not there while the grades are switched off
      (beat == 0 ? stage.mark('study-gpa') : null) ?? row('MATH 162'),
    ),
    TourStop.groups => TourCue(stage.mark('groups-leaderboard')),
    TourStop.campus => TourCue(stage.mark('campus-list')),
    TourStop.events => TourCue(
      beat == 0
          ? row(words.tourGames)
          : find((widget) => widget is NumerSheetFrame),
      press: beat == 0,
      covers: beat == 0,
    ),
    TourStop.muto => TourCue(
      icon(beat == 0 ? Icons.favorite_outline_rounded : Icons.favorite_rounded),
      press: beat == 0,
    ),
    TourStop.clavis => TourCue(
      switch (beat) {
        0 => find(
          (widget) =>
              widget is NumerPressable &&
              widget.onTap != null &&
              widget.semanticLabel?.endsWith(
                    lookupPianoRoomLocalizations(
                      Localizations.localeOf(stage.context),
                    ).available,
                  ) ==
                  true,
          visible: true,
        ),
        1 => find(
          (widget) => widget is FilledButton && widget.onPressed != null,
        ),
        _ => find(
          (widget) =>
              widget is NumerPressable &&
              widget.semanticLabel?.endsWith(
                    lookupPianoRoomLocalizations(
                      Localizations.localeOf(stage.context),
                    ).ownSlot,
                  ) ==
                  true,
          visible: true,
        ),
      },
      press: beat < 2,
      radius: 16,
    ),
    TourStop.rooms => TourCue(
      beat == 0 ? tip(words.roomsShowDay) : stage.mark('rooms-content'),
      press: beat == 0,
    ),
    TourStop.schedule => TourCue(switch (beat) {
      0 => tip(words.buildTitle),
      1 => key(('MATH 162', 'R', 0)),
      2 => stage.find((widget) {
        final value = widget.key;
        return value is ValueKey &&
            switch (value.value) {
              ('place', int _, int _) => true,
              _ => false,
            };
      }).firstOrNull,
      3 => key(('MATH 162', 'R', 0)),
      4 => text(words.buildMornings),
      5 => tip(words.save),
      6 => find(
        (widget) => widget is NumerWordChoice && widget.label.endsWith('(2)'),
      ),
      _ => key('grid'),
    }, press: beat < 7),
    TourStop.settings => TourCue(
      switch (beat) {
        0 => stage.mark('settings-look'),
        1 => swatch(words.emeraldPreset),
        2 => swatch(words.coralPreset),
        3 => swatch(words.tourOriginalAccent),
        _ => stage.mark('settings-palette'),
      },
      press: beat < 4,
      scroll: beat > 0 && beat < 4,
      covers: beat == 0,
    ),
  };
}

int tourBeats(TourStop stop) => switch (stop) {
  TourStop.rings ||
  TourStop.week ||
  TourStop.streak ||
  TourStop.study ||
  TourStop.habits ||
  TourStop.events ||
  TourStop.muto ||
  TourStop.rooms => 2,
  TourStop.clavis => 3,
  TourStop.settings => 5,
  TourStop.schedule => 8,
  _ => 1,
};
