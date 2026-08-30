import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/swipe_row.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/custom_color_picker.dart';

import '../widgets/habit_colors.dart';
import 'habit_category_choices.dart';
import 'habit_form_parts.dart';
import 'habit_sheet_frame.dart';

const _cell = 48.0;

class HabitCategoryStep extends StatelessWidget {
  const HabitCategoryStep({
    super.key,
    required this.focus,
    required this.name,
    required this.color,
    required this.icon,
    required this.isTaken,
    required this.onColor,
    required this.onOwnColor,
    required this.onIcon,
  });

  final NumerSheetFocusMode focus;
  final TextEditingController name;
  final Color color;
  final IconData icon;
  final bool isTaken;
  final ValueChanged<Color> onColor;
  final VoidCallback onOwnColor;
  final ValueChanged<IconData> onIcon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTyping = focus.hidesChrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HabitSides(
          key: const ValueKey('name'),
          child: HabitField(
            key: const ValueKey('category_name_input'),
            controller: name,
            focusNode: focus.nodeFor('category'),
            hint: l10n.habitCategoryNameLabel,
            formatters: habitNameFormatters,
          ),
        ),
        if (isTaken) HabitSides(child: HabitHint(l10n.habitCategoryTaken)),
        if (!isTyping) ...[
          const SizedBox(height: NumerSpace.lg),
          _colors(context, l10n),
          const SizedBox(height: NumerSpace.md),
          _icons(context, l10n),
        ],
      ],
    );
  }

  Widget _colors(BuildContext context, AppLocalizations l10n) {
    final chosen = habitColors.indexOf(color);
    final isOwn = chosen < 0;
    return SwipeRow(
      side: habitSheetSide,
      selected: isOwn ? habitColors.length : chosen,
      children: [
        for (final (index, choice) in habitColors.indexed)
          _pick(
            label: l10n.habitColorNumber(index + 1),
            isSelected: index == chosen,
            onTap: () => onColor(choice),
            child: _circle(
              context,
              isSelected: index == chosen,
              child: HabitDot(choice),
            ),
          ),
        _pick(
          label: l10n.customColor,
          isSelected: isOwn,
          onTap: onOwnColor,
          child: _circle(
            context,
            isSelected: isOwn,
            child: HueCircle(size: 28, picked: isOwn ? color : null),
          ),
        ),
      ],
    );
  }

  Widget _circle(
    BuildContext context, {
    required bool isSelected,
    required Widget child,
  }) => Container(
    width: 36,
    height: 36,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: isSelected
          ? Border.all(width: 2, color: Theme.of(context).colorScheme.onSurface)
          : null,
    ),
    child: child,
  );

  Widget _icons(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return SwipeRow(
      side: habitSheetSide,
      selected: habitCategoryIcons.indexOf(icon),
      children: [
        for (final (index, choice) in habitCategoryIcons.indexed)
          _pick(
            label: l10n.habitIconNumber(index + 1),
            isSelected: choice == icon,
            onTap: () => onIcon(choice),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: choice == icon ? habitTint(scheme, color) : null,
                border: choice == icon
                    ? Border.all(width: 2, color: habitInk(scheme, color))
                    : null,
              ),
              child: Icon(
                choice,
                size: 22,
                color: choice == icon
                    ? habitInk(scheme, color)
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Widget _pick({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required Widget child,
  }) => NumerPressable(
    semanticLabel: label,
    selected: isSelected,
    onTap: () {
      HapticFeedback.selectionClick();
      onTap();
    },
    child: SizedBox.square(
      dimension: _cell,
      child: Center(child: child),
    ),
  );
}
