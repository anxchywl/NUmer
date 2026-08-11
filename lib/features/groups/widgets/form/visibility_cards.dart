import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../../models/group.dart';

const _chosenFill = 0.3;

(String, IconData) visibilityLook(
  AppLocalizations l10n,
  GroupVisibility visibility,
) => switch (visibility) {
  GroupVisibility.public => (l10n.public, Icons.public),
  GroupVisibility.private => (l10n.private, Icons.lock),
};

// what the choice means for who gets in
class VisibilityNote extends StatelessWidget {
  const VisibilityNote(this.visibility, {super.key});

  final GroupVisibility visibility;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedSwitcher(
      duration: NumerMotion.of(context, NumerMotion.base),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: Text(key: ValueKey(visibility), switch (visibility) {
        GroupVisibility.public => l10n.visibilityPublicNote,
        GroupVisibility.private => l10n.visibilityPrivateNote,
      }, style: context.text.label),
    );
  }
}

class VisibilityCards extends StatelessWidget {
  const VisibilityCards({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final GroupVisibility selected;
  final ValueChanged<GroupVisibility> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 14,
    children: [
      for (final visibility in GroupVisibility.values)
        Expanded(child: _card(context, visibility)),
    ],
  );

  Widget _card(BuildContext context, GroupVisibility visibility) {
    final scheme = Theme.of(context).colorScheme;
    final (label, icon) = visibilityLook(
      AppLocalizations.of(context)!,
      visibility,
    );
    final isChosen = visibility == selected;
    return NumerPressable(
      selected: isChosen,
      onTap: () => onSelect(visibility),
      child: AnimatedContainer(
        duration: NumerMotion.of(context, NumerMotion.base),
        padding: const EdgeInsets.symmetric(
          vertical: NumerSpace.lg,
          horizontal: NumerSpace.md,
        ),
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(
            alpha: isChosen ? _chosenFill : 0,
          ),
          borderRadius: BorderRadius.circular(NumerRadius.tile),
          border: Border.all(
            width: 2,
            color: isChosen ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Column(
          spacing: NumerSpace.sm,
          children: [
            Icon(
              icon,
              size: 32,
              color: isChosen ? scheme.primary : scheme.onSurfaceVariant,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: context.text.heading.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isChosen ? scheme.primary : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
