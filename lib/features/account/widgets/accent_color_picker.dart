import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/color_swatches.dart';

// recolouring the whole app takes longer than a frame of the drag
const _settle = Duration(milliseconds: 120);

// the accent changes at once, the app around the sheet shows it
class AccentColorPicker extends StatefulWidget {
  const AccentColorPicker({super.key});

  @override
  State<AccentColorPicker> createState() => _AccentColorPickerState();
}

class _AccentColorPickerState extends State<AccentColorPicker> {
  late final AppState _state = context.read<AppState>();
  bool _hasPicker = false;
  Color? _picked;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    // the app may not rebuild while this one leaves
    if (_picked != null) scheduleMicrotask(_apply);
    super.dispose();
  }

  void _pick(Color color) {
    _picked = color;
    _timer?.cancel();
    _timer = Timer(_settle, _apply);
  }

  void _apply() {
    final color = _picked;
    _picked = null;
    if (color != null) unawaited(_state.setAccentColor(color));
  }

  void _choose(Color color) {
    _timer?.cancel();
    _picked = null;
    setState(() => _hasPicker = false);
    unawaited(_state.setAccentColor(color));
  }

  // round the hues, the course palette fills what the presets leave out
  List<(Color, String)> _choices(AppLocalizations l10n, AppState state) {
    final [_, orange, yellow, _, _, _, _, lime, _, cyan, brown, magenta, pink] =
        namedCourseColors(l10n);
    return [
      (const Color(0xFF448AFF), l10n.defaultPreset),
      cyan,
      (const Color(0xFF10B981), l10n.emeraldPreset),
      lime,
      yellow,
      orange,
      (const Color(0xFFFF7F50), l10n.coralPreset),
      (const Color(0xFFF43F5E), l10n.rosePreset),
      pink,
      magenta,
      (const Color(0xFF7C3AED), l10n.indigoPreset),
      brown,
      // saved by hand in an older version
      for (final preset in state.userColorPresets)
        (Color(preset.colorValue), preset.name),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColorSwatches(
          choices: _choices(AppLocalizations.of(context)!, state),
          color: state.accentColor,
          onPick: _choose,
          onCustom: () => setState(() => _hasPicker = !_hasPicker),
        ),
        ColorPickerFold(
          isOpen: _hasPicker,
          color: state.accentColor,
          onChanged: _pick,
        ),
      ],
    );
  }
}
