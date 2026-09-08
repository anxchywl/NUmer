import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'monster_caption.dart';
import 'monster_index.dart';
import 'monster_stage.dart';
import 'monster_traits.dart';

const _size = 176.0;

// the words wait until the new one has landed
const _words = Duration(milliseconds: 700);

// the avatar, who it is, and the one button that makes another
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
    final number = monsterNumberOf(index);
    final caption = number == null
        ? null
        : captionOf(MonsterTraits(number), l10n);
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
        if (caption != null) ...[
          const SizedBox(height: NumerSpace.md),
          _Words(key: ValueKey(index), caption: caption),
        ],
        const SizedBox(height: NumerSpace.lg),
        FilledButton(
          onPressed: () => onChanged(generateAvatarIndex(index)),
          child: Text(l10n.generateAvatar),
        ),
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({super.key, required this.caption});

  final MonsterCaption caption;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: NumerMotion.of(context, _words),
    curve: const Interval(.45, 1, curve: Curves.ease),
    builder: (context, shown, child) => FadeTransition(
      opacity: AlwaysStoppedAnimation(shown),
      child: Transform.translate(
        offset: Offset(0, (1 - shown) * NumerSpace.sm),
        child: child,
      ),
    ),
    child: Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        children: [
          Text(
            caption.title,
            style: context.text.heading,
            textAlign: TextAlign.center,
          ),
          Text(
            caption.line,
            style: context.text.item.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
