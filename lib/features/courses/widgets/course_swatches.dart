import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/custom_color_picker.dart';
import 'package:numer_app/shared/widgets/swipe_row.dart';

import '../course_format.dart';

const _size = 36.0;

// touched wider than drawn, the circles keep their places
const _target = 48.0;

// in the order of courseColorChoices
const courseColorNames = [
  'red',
  'orange',
  'yellow',
  'green',
  'blue',
  'indigo',
  'violet',
  'lime',
  'teal',
  'cyan',
  'brown',
  'magenta',
  'pink',
];

// all colours in one line to swipe, after the last one any other
class CourseSwatches extends StatelessWidget {
  const CourseSwatches({
    super.key,
    required this.color,
    required this.onPick,
    required this.onCustom,
  });

  final Color color;
  final ValueChanged<Color> onPick;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isChoice = courseColorChoices.any(_isChosen);
    final chosen = courseColorChoices.indexWhere(_isChosen);
    return SwipeRow(
      // the circle of every hue is the last one
      selected: isChoice ? chosen : courseColorChoices.length,
      children: [
        for (final (index, choice) in courseColorChoices.indexed)
          _swatch(
            label: l10n.courseColorName(courseColorNames[index]),
            isSelected: _isChosen(choice),
            onTap: () => onPick(choice),
            child: _circle(context, choice),
          ),
        _swatch(
          label: l10n.customColor,
          isSelected: !isChoice,
          onTap: onCustom,
          child: HueCircle(size: _size, picked: isChoice ? null : color),
        ),
      ],
    );
  }

  bool _isChosen(Color choice) => color.toARGB32() == choice.toARGB32();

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
