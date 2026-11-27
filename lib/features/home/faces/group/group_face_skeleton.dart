import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../grid/home_widget.dart';
import '../face_text.dart';

const _bars = [0.7, 1.0, 0.4];
const _mates = 5;

// the week of a group that is still on its way, its name may be known
class GroupFaceSkeleton extends StatelessWidget {
  const GroupFaceSkeleton({super.key, required this.size, required this.name});

  final HomeWidgetSize size;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = FaceName(
      name.isEmpty ? l10n.homeGroupTitle : name,
      context.text.label,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: switch (size) {
          HomeWidgetSize.small => _small(context, title),
          HomeWidgetSize.medium => _medium(context, title),
          HomeWidgetSize.large => _large(context, title),
        },
      ),
    );
  }

  Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
    child: child,
  );

  List<Widget> _small(BuildContext context, Widget title) => [
    _inset(title),
    Expanded(
      child: _inset(
        FaceBlock(
          child: NumerSkeletonShape(
            child: Column(
              children: [
                NumerSkeletonLine(context.text.figureLarge, share: 0.4),
                NumerSkeletonLine(context.text.label, share: 0.8),
              ],
            ),
          ),
        ),
      ),
    ),
  ];

  List<Widget> _medium(BuildContext context, Widget title) => [
    _inset(title),
    _inset(
      NumerSkeletonShape(
        child: NumerSkeletonLine(context.text.pageTitle, share: 0.5),
      ),
    ),
    const Spacer(),
    NumerSkeletonShape(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            for (var i = 0; i < _mates; i++)
              Expanded(
                child: Column(
                  spacing: NumerSpace.xs,
                  children: [
                    const NumerSkeletonBox(
                      width: 48,
                      height: 48,
                      radius: NumerRadius.lg,
                    ),
                    _centred(context.text.label, 32),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  ];

  List<Widget> _large(BuildContext context, Widget title) => [
    _inset(
      Row(
        spacing: NumerSpace.md,
        children: [
          Expanded(child: title),
          NumerSkeletonShape(
            child: NumerSkeletonLine(context.text.itemStrong, width: 136),
          ),
        ],
      ),
    ),
    const SizedBox(height: NumerSpace.lg),
    Expanded(
      child: _inset(
        NumerSkeletonShape(
          child: Row(
            spacing: NumerSpace.md,
            children: [
              for (final share in _bars) Expanded(child: _bar(context, share)),
            ],
          ),
        ),
      ),
    ),
    const SizedBox(height: NumerSpace.md),
    _inset(
      Divider(
        height: 1,
        thickness: 1,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    ),
    const SizedBox(height: NumerSpace.sm),
    for (var i = 0; i < 2; i++) _inset(_below(context)),
  ];

  Widget _bar(BuildContext context, double share) => Column(
    children: [
      Expanded(
        child: FractionallySizedBox(
          alignment: Alignment.bottomCenter,
          heightFactor: share,
          child: const NumerSkeletonBox(
            width: double.infinity,
            radius: NumerRadius.md,
          ),
        ),
      ),
      const SizedBox(height: NumerSpace.xs),
      _centred(context.text.label, 48),
      _centred(context.text.label, 56),
    ],
  );

  Widget _below(BuildContext context) => SizedBox(
    height: 52,
    child: NumerSkeletonShape(
      child: Row(
        children: [
          Expanded(child: NumerSkeletonLine(context.text.item, share: 0.4)),
          NumerSkeletonLine(context.text.item, width: 56),
        ],
      ),
    ),
  );

  Widget _centred(TextStyle? style, double width) =>
      Center(heightFactor: 1, child: NumerSkeletonLine(style, width: width));
}
