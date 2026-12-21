import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/word_line.dart';

import 'room_parts.dart';
import 'room_texts.dart';

const libraryBlock = 'library';

// every block in one swipable line, the library is one of them
class BlockLine extends StatelessWidget {
  const BlockLine({
    super.key,
    required this.blocks,
    required this.selected,
    required this.onSelect,
  });

  final List<String> blocks;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return WordLine(
      values: [...blocks, libraryBlock],
      labelOf: (block) =>
          block == libraryBlock ? l10n.roomsLibrary : blockName(l10n, block),
      selected: selected,
      onSelect: onSelect,
      sideInset: roomsSide - NumerSpace.sm,
    );
  }
}
