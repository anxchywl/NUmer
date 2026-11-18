import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'room_parts.dart';
import 'room_texts.dart';

const libraryBlock = 'library';

// every block in one swipable line, the library is one of them
class BlockLine extends StatefulWidget {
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
  State<BlockLine> createState() => _BlockLineState();
}

class _BlockLineState extends State<BlockLine> {
  final _chosen = GlobalKey();

  @override
  void initState() {
    super.initState();
    // the remembered block may stand beyond the edge
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(Duration.zero));
  }

  @override
  void didUpdateWidget(BlockLine old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _show(NumerMotion.of(context, NumerMotion.slow));
    });
  }

  void _show(Duration duration) {
    final chosen = _chosen.currentContext;
    if (chosen == null) return;
    Scrollable.ensureVisible(
      chosen,
      alignment: 0.5,
      duration: duration,
      curve: NumerMotion.enter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: roomsSide - NumerSpace.sm,
      ),
      child: Row(
        spacing: NumerSpace.sm,
        children: [
          for (final block in [...widget.blocks, libraryBlock])
            NumerWordChoice(
              key: block == widget.selected ? _chosen : null,
              label: block == libraryBlock
                  ? l10n.roomsLibrary
                  : blockName(l10n, block),
              isSelected: block == widget.selected,
              onTap: () => widget.onSelect(block),
            ),
        ],
      ),
    );
  }
}
