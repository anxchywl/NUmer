import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'custom_color_picker.dart';
import 'swipe_row.dart';

const _size = 36.0;

// touched wider than drawn, the circles keep their places
const _target = 48.0;

// all colours in one line to swipe, after the last one any other
class ColorSwatches extends StatelessWidget {
  const ColorSwatches({
    super.key,
    required this.choices,
    required this.color,
    required this.onPick,
    required this.onCustom,
  });

  final List<(Color, String)> choices;

  // null while nothing is chosen
  final Color? color;
  final ValueChanged<Color> onPick;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final chosen = choices.indexWhere((choice) => _isChosen(choice.$1));
    final isCustom = color != null && chosen < 0;
    return SwipeRow(
      // the circle of every hue is the last one
      selected: isCustom ? choices.length : chosen,
      children: [
        for (final (choice, label) in choices)
          _swatch(
            label: label,
            isSelected: _isChosen(choice),
            onTap: () => onPick(choice),
            child: _circle(context, choice),
          ),
        _swatch(
          label: AppLocalizations.of(context)!.customColor,
          isSelected: isCustom,
          onTap: onCustom,
          child: HueCircle(size: _size, picked: isCustom ? color : null),
        ),
      ],
    );
  }

  bool _isChosen(Color choice) => color?.toARGB32() == choice.toARGB32();

  Widget _swatch({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required Widget child,
  }) => NumerPressable(
    semanticLabel: label,
    selected: isSelected,
    onTap: onTap,
    child: SizedBox.square(
      dimension: _target,
      child: Align(alignment: AlignmentDirectional.centerStart, child: child),
    ),
  );

  Widget _circle(BuildContext context, Color choice) => Container(
    width: _size,
    height: _size,
    decoration: BoxDecoration(
      color: choice,
      shape: BoxShape.circle,
      border: _isChosen(choice)
          ? Border.all(width: 3, color: Theme.of(context).colorScheme.onSurface)
          : null,
    ),
  );
}

// the picker of any colour, under the swatches once it is asked for
class ColorPickerFold extends StatelessWidget {
  const ColorPickerFold({
    super.key,
    required this.isOpen,
    required this.color,
    required this.onChanged,
  });

  final bool isOpen;
  final Color color;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) => AnimatedCrossFade(
    duration: NumerMotion.of(context, NumerMotion.slow),
    crossFadeState: isOpen
        ? CrossFadeState.showSecond
        : CrossFadeState.showFirst,
    firstChild: const SizedBox(width: double.infinity),
    secondChild: Padding(
      padding: const EdgeInsets.only(top: NumerSpace.lg),
      child: CustomColorPicker(initial: color, onChanged: onChanged),
    ),
  );
}
