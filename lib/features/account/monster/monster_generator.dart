import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'monster_index.dart';
import 'monster_stage.dart';

const _size = 176.0;

// the avatar and the one button that makes another
class MonsterGenerator extends StatelessWidget {
  const MonsterGenerator({
    super.key,
    required this.index,
    required this.name,
    required this.onChanged,
    this.colorValue,
  });

  final int? index;
  final String name;
  final int? colorValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ExcludeSemantics(
            child: MonsterStage(
              index: index,
              size: _size,
              name: name,
              colorValue: colorValue,
            ),
          ),
        ),
        const SizedBox(height: NumerSpace.lg),
        FilledButton(
          onPressed: () => onChanged(generateAvatarIndex(index)),
          child: Text(l10n.generateAvatar),
        ),
      ],
    );
  }
}
