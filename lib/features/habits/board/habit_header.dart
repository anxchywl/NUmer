import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _circle = 32.0;

class HabitHeader extends StatelessWidget {
  const HabitHeader({
    super.key,
    required this.isEditing,
    required this.onAdd,
    required this.onCalendar,
    required this.onDone,
  });

  final bool isEditing;
  final VoidCallback onAdd;
  final VoidCallback onCalendar;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ShellHeader(
      title: Text(l10n.habitsNavLabel),
      actions: [
        NumerIconAction(
          tooltip: l10n.habitsAddHabit,
          icon: const Icon(Icons.add),
          onPressed: onAdd,
        ),
        NumerIconAction(
          tooltip: l10n.habitsCalendarTitle,
          icon: const Icon(Icons.calendar_month_outlined),
          onPressed: onCalendar,
        ),
      ],
      editing: isEditing ? _editing(context, l10n) : null,
    );
  }

  Widget _editing(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NumerIconAction(
          tooltip: l10n.habitsAddHabit,
          onPressed: onAdd,
          icon: Container(
            width: _circle,
            height: _circle,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.add, size: 20, color: scheme.onPrimaryContainer),
          ),
        ),
        NumerPressable(
          onTap: onDone,
          child: Container(
            height: 48,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
            child: Text(
              l10n.done,
              style: context.text.itemStrong.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
