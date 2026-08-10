import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../widgets/habit_colors.dart';
import 'habit_category_choices.dart';
import 'habit_form_parts.dart';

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
    required this.onIcon,
  });

  final NumerSheetFocusMode focus;
  final TextEditingController name;
  final Color color;
  final IconData icon;
  final bool isTaken;
  final ValueChanged<Color> onColor;
  final ValueChanged<IconData> onIcon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTyping = focus.hidesChrome;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HabitField(
          key: const ValueKey('category_name_input'),
          controller: name,
          focusNode: focus.nodeFor('category'),
          hint: l10n.habitCategoryNameLabel,
          formatters: habitNameFormatters,
        ),
        if (isTaken) HabitHint(l10n.habitCategoryTaken),
        if (!isTyping) ...[
          const SizedBox(height: NumerSpace.lg),
          _colors(context, l10n),
          const SizedBox(height: NumerSpace.md),
          _icons(context, l10n),
        ],
      ],
    );
  }

  Widget _colors(BuildContext context, AppLocalizations l10n) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      for (final (index, choice) in habitColors.indexed)
        _pick(
          label: l10n.habitColorNumber(index + 1),
          isSelected: choice == color,
          onTap: () => onColor(choice),
          child: Container(
            width: 36,
            height: 36,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: choice == color
                  ? Border.all(
                      width: 2,
                      color: Theme.of(context).colorScheme.onSurface,
                    )
                  : null,
            ),
            child: HabitDot(choice),
          ),
        ),
    ],
  );

  Widget _icons(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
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
