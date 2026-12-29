import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/color_swatches.dart';

const firstAccent = Color(0xFF448AFF);
const emeraldAccent = Color(0xFF10B981);
const coralAccent = Color(0xFFFF7F50);

// recolouring the whole app takes longer than a frame of the drag
const _settle = Duration(milliseconds: 120);

// the accent changes at once, the app around the sheet shows it
class AccentColorPicker extends StatelessWidget {
  const AccentColorPicker({super.key, required this.onMix});

  final VoidCallback onMix;

  // round the hues, the course palette fills what the presets leave out
  List<(Color, String)> _choices(AppLocalizations l10n, AppState state) {
    final [_, orange, yellow, _, _, _, _, lime, _, cyan, brown, magenta, pink] =
        namedCourseColors(l10n);
    return [
      (firstAccent, l10n.defaultPreset),
      cyan,
      (emeraldAccent, l10n.emeraldPreset),
      lime,
      yellow,
      orange,
      (coralAccent, l10n.coralPreset),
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
    return ColorSwatches(
      choices: _choices(AppLocalizations.of(context)!, state),
      color: state.accentColor,
      onPick: state.setAccentColor,
      onCustom: onMix,
    );
  }
}

class AccentMixer extends StatefulWidget {
  const AccentMixer({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<AccentMixer> createState() => _AccentMixerState();
}

class _AccentMixerState extends State<AccentMixer> {
  late final AppState _state = context.read<AppState>();
  late final Color _initial = _state.accentColor;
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

  @override
  Widget build(BuildContext context) =>
      ColorMixer(color: _initial, onChanged: _pick, onDone: widget.onDone);
}
