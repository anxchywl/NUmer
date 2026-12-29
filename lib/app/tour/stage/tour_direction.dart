import 'package:flutter/material.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/hold_menu_item.dart';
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
    this.isSheet = false,
    this.radius = 22,
    this.carryTo,
  });

  final BuildContext? target;
  final bool press;
  final bool scroll;

  // the press opens a sheet over what is shown
  final bool covers;

  // the target is that whole sheet
  final bool isSheet;
  final double radius;

  // the press holds on and takes the target there
  final BuildContext? carryTo;
}

TourCue tourCue(TourStageState stage, TourStop stop, int beat) {
  final words = AppLocalizations.of(stage.context)!;
  BuildContext? find(
    bool Function(Widget) matches, {
    bool visible = false,
    double below = 0,
  }) {
    final whole = stage.viewport;
    final bounds = whole == null
        ? null
        : Rect.fromLTRB(
            whole.left,
            whole.top + whole.height * below,
            whole.right,
            whole.bottom,
          );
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
  // the whole row around something, as wide as most of the screen
  BuildContext? row(BuildContext? word, {double part = 0.7}) {
    final wide = (stage.viewport?.width ?? 0) * part;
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
  BuildContext? button(String named) => find(
    (widget) =>
        widget is NumerPressable &&
        (widget.semanticLabel?.contains(named) ?? false),
  );
  BuildContext? tip(String value) => find(
    (widget) =>
        widget is NumerIconAction && widget.tooltip == value ||
        widget is NumerSheetBarAction && widget.tooltip == value ||
        widget is Tooltip && widget.message == value,
  );
  BuildContext? swatch(Color color) => find(
    (widget) =>
        widget is Container &&
        switch (widget.decoration) {
          BoxDecoration(shape: BoxShape.circle, color: final shown) =>
            shown?.toARGB32() == color.toARGB32(),
          _ => false,
        },
  );
  // the grades are not offered while they are switched off
  final newWidget = stage.widget.hasGpa
      ? HomeWidgetKind.gpa
      : HomeWidgetKind.group;
  return switch (stop) {
    TourStop.rings => TourCue(
      switch (beat) {
        0 => stage.mark('home-today'),
        1 || 2 => stage.mark('home-habits'),
        3 => find(
          (widget) =>
              widget is HoldMenuItem && widget.label == words.homeSizeMedium,
        ),
        4 => tip(words.homeAddWidget),
        5 => key(newWidget),
        6 => find((widget) => widget is FilledButton),
        7 => stage.mark('home-done'),
        _ => stage.mark('home-${newWidget.name}'),
      },
      press: beat > 0 && beat < 8,
      covers: beat == 4,
      carryTo: beat == 1 ? stage.mark('home-today') : null,
    ),
    TourStop.habits => TourCue(
      stage.mark('habit-$tourHabitId'),
      press: beat == 0,
      scroll: true,
      radius: 24,
    ),
    TourStop.study => TourCue(
      // the figure is not there while the grades are switched off
      (beat == 0 ? stage.mark('study-gpa') : null) ?? row(text(tourMath)),
    ),
    TourStop.groups => TourCue(
      beat == 0
          ? button(words.tourDaniyar)
          : find((widget) => widget is UserSubjectsBottomSheet),
      press: beat == 0,
      covers: beat == 0,
      isSheet: beat == 1,
    ),
    TourStop.events => TourCue(
      beat == 0
          ? row(text(words.tourGames))
          : find((widget) => widget is NumerSheetFrame),
      press: beat == 0,
      covers: beat == 0,
      isSheet: beat == 1,
    ),
    // the ways to write are only shown, a press would open another app
    TourStop.muto => TourCue(
      beat == 0
          ? button(words.tourLamp)
          : row(find((widget) => widget is FilledButton), part: 0.85),
      press: beat == 0,
      covers: beat == 0,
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
          // low enough to stay in sight once the words have moved up
          below: 0.35,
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
      beat == 0 ? tip(words.roomsShowDay) : stage.mark('rooms-day'),
      press: beat == 0,
    ),
    TourStop.settings => TourCue(
      switch (beat) {
        0 => row(text(words.appearance)),
        1 => swatch(emeraldAccent),
        2 => swatch(coralAccent),
        3 => swatch(stage.widget.state.original),
        _ => find((widget) => widget is NumerSheetFrame),
      },
      press: beat < 4,
      covers: beat == 0,
      isSheet: beat == 4,
    ),
    TourStop.schedule => TourCue(switch (beat) {
      0 => tip(words.buildTitle),
      1 => key((tourMath, 'R', 0)),
      2 => stage.find((widget) {
        final value = widget.key;
        return value is ValueKey &&
            switch (value.value) {
              ('place', int _, int _) => true,
              _ => false,
            };
      }).firstOrNull,
      3 => key((tourMath, 'R', 0)),
      4 => tip(words.save),
      5 => find(
        (widget) => widget is NumerWordChoice && widget.label.endsWith('(2)'),
      ),
      _ => key('grid'),
    }, press: beat < 6),
  };
}

int tourBeats(TourStop stop) => switch (stop) {
  TourStop.rings => 9,
  TourStop.clavis => 3,
  TourStop.schedule => 7,
  TourStop.settings => 5,
  _ => 2,
};

// long enough to read what is new, a step without new words follows sooner
Duration tourPause(
  TourStop stop,
  int beat, {
  required bool isSaid,
  required bool presses,
}) => Duration(
  milliseconds: switch (presses) {
    _ when beat + 1 >= tourBeats(stop) => 2450,
    false => 1600,
    true => isSaid ? 900 : 1400,
  },
);
