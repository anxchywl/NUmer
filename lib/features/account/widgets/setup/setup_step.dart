import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../../data/profile_name.dart';
import '../../monster/monster_index.dart';
import '../../monster/monster_reward_row.dart';
import '../../monster/monster_stage.dart';

const _largest = 264.0;
const _smallest = 160.0;

// one question in the middle of the page, or right over the keyboard while typing
class SetupStep extends StatelessWidget {
  const SetupStep({super.key, required this.focus, required this.children});

  final NumerSheetFocusMode focus;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: Container(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        padding: const EdgeInsets.all(NumerSpace.lg),
        alignment: focus.hidesChrome
            ? Alignment.bottomCenter
            : Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    ),
  );
}

class SetupQuestion extends StatelessWidget {
  const SetupQuestion(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: NumerSpace.xxl),
    child: Semantics(
      header: true,
      child: Text(
        words,
        textAlign: TextAlign.center,
        style: context.text.figure.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}

class SetupCharacter extends StatelessWidget {
  const SetupCharacter({
    super.key,
    required this.index,
    required this.longestStreak,
    required this.onChanged,
  });

  final int index;
  final int longestStreak;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ExcludeSemantics(
        child: MonsterStage(
          index: index,
          size: math.max(
            _smallest,
            math.min(_largest, MediaQuery.sizeOf(context).height * 0.31),
          ),
        ),
      ),
      MonsterRewardRow(
        longest: longestStreak,
        index: index,
        onChanged: onChanged,
      ),
      const SizedBox(height: NumerSpace.xl),
      FilledButton(
        onPressed: () => onChanged(generateAvatarIndex(index)),
        child: Text(AppLocalizations.of(context)!.generateAvatar),
      ),
      const SizedBox(height: NumerSpace.xl),
    ],
  );
}

// the name as it will be read, a pen beside it says that it can be changed
class SetupName extends StatelessWidget {
  const SetupName({super.key, required this.controller, required this.node});

  final TextEditingController controller;
  final FocusNode node;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final error = controller.text.isEmpty
        ? null
        : profileNameError(l10n, controller.text);
    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: node.requestFocus,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: NumerSpace.sm,
            children: [
              // as wide as the pen, so the name stays in the middle
              const SizedBox(width: 20),
              Flexible(child: IntrinsicWidth(child: _field(context, l10n))),
              ExcludeSemantics(
                child: Icon(
                  Icons.edit_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (error != null)
          Text(
            error,
            textAlign: TextAlign.center,
            style: context.text.label.copyWith(color: scheme.error),
          ),
      ],
    );
  }

  Widget _field(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final style = context.text.pageTitle.copyWith(color: scheme.onSurface);
    return TextField(
      controller: controller,
      focusNode: node,
      textAlign: TextAlign.center,
      maxLines: null,
      keyboardType: TextInputType.name,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.name],
      inputFormatters: profileNameFormatters,
      style: style,
      decoration: InputDecoration(
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
        hintText: l10n.nameHint,
        hintStyle: style.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}
