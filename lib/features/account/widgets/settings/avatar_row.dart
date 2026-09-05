import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../../models/profile_avatar.dart';
import '../universal_avatar.dart';

const _size = 56.0;
const _ring = 3.0;
const _slot = _size + NumerSpace.md;

// the initials and every picture in one line to swipe
class AvatarRow extends StatefulWidget {
  const AvatarRow({
    super.key,
    required this.name,
    required this.selected,
    required this.color,
    required this.onPick,
  });

  final String name;

  // null for the initials
  final int? selected;

  // of the picture, its own one without it
  final int? color;
  final ValueChanged<int?> onPick;

  @override
  State<AvatarRow> createState() => _AvatarRowState();
}

class _AvatarRowState extends State<AvatarRow> {
  // the initials come first
  late final _scroll = ScrollController(
    initialScrollOffset: math.max(0, ((widget.selected ?? -1) - 1) * _slot),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _size,
    child: ListView.builder(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      // runs on to the edges of the sheet
      clipBehavior: Clip.none,
      itemExtent: _slot,
      itemCount: profileAvatarOptions.length + 1,
      itemBuilder: (context, place) =>
          _avatar(context, place == 0 ? null : place - 1),
    ),
  );

  Widget _avatar(BuildContext context, int? index) {
    final l10n = AppLocalizations.of(context)!;
    final isSelected = index == widget.selected;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: NumerPressable(
        semanticLabel: index == null
            ? l10n.avatarFromInitials
            : l10n.habitIconNumber(index + 1),
        selected: isSelected,
        onTap: () => widget.onPick(index),
        child: Container(
          foregroundDecoration: isSelected
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: _ring,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                )
              : null,
          child: UniversalAvatar(
            name: widget.name,
            avatarIndex: index,
            avatarColorValue: widget.color,
            size: _size,
          ),
        ),
      ),
    );
  }
}
