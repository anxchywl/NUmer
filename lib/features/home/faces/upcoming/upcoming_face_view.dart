import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import '../home_face_frame.dart';
import '../parts/face_pill.dart';
import 'upcoming_face_data.dart';
import 'upcoming_large.dart';
import 'upcoming_parts.dart';
import 'upcoming_texts.dart';

class UpcomingFaceView extends StatelessWidget {
  const UpcomingFaceView({
    super.key,
    required this.data,
    required this.size,
    this.onOpen,
    this.onBrowse,
  });

  final UpcomingFaceData data;
  final HomeWidgetSize size;
  final ValueChanged<UpcomingItem>? onOpen;

  // null while there is no module to find events in
  final VoidCallback? onBrowse;

  VoidCallback? get _open {
    final next = data.next;
    if (next == null) return onBrowse;
    final open = onOpen;
    return open == null || !data.canOpen(next) ? null : () => open(next);
  }

  @override
  Widget build(BuildContext context) {
    final texts = UpcomingTexts(AppLocalizations.of(context)!, data);
    final next = data.next;
    return HomeFaceFrame(
      size: size,
      onTap: _open,
      semanticLabel: size != HomeWidgetSize.small
          ? null
          : next != null
          ? texts.semantics(next)
          : [
              texts.l10n.homeUpcomingNone,
              if (onBrowse != null) texts.l10n.homeUpcomingBrowse,
            ].join(', '),
      child: switch (size) {
        HomeWidgetSize.small => Padding(
          padding: const EdgeInsets.all(NumerSpace.lg),
          child: next == null
              ? _smallEmpty(context, texts)
              : UpcomingHero(item: next, texts: texts),
        ),
        HomeWidgetSize.medium => Padding(
          padding: const EdgeInsets.all(NumerSpace.lg),
          child: next == null
              ? _mediumEmpty(context, texts)
              : _medium(context, texts, next),
        ),
        HomeWidgetSize.large => UpcomingLarge(
          texts: texts,
          onOpen: onOpen,
          onBrowse: onBrowse,
        ),
      },
    );
  }

  Widget _smallEmpty(BuildContext context, UpcomingTexts texts) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texts.l10n.upcomingTitle, maxLines: 1, style: text.label),
        const Spacer(),
        Text(texts.l10n.homeUpcomingNone, maxLines: 3, style: text.item),
        if (onBrowse != null) ...[
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              texts.l10n.homeUpcomingBrowse,
              style: text.itemStrong.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _mediumEmpty(BuildContext context, UpcomingTexts texts) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(texts.l10n.upcomingTitle, maxLines: 1, style: text.label),
        const SizedBox(height: NumerSpace.xs),
        Text(texts.l10n.homeUpcomingNone, maxLines: 1, style: text.item),
        const SizedBox(height: 2),
        Text(
          texts.l10n.homeUpcomingHint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.label.copyWith(fontWeight: FontWeight.w400),
        ),
        const Spacer(),
        if (onBrowse != null)
          FacePill(label: texts.l10n.homeUpcomingBrowse, onTap: onBrowse),
      ],
    );
  }

  Widget _medium(BuildContext context, UpcomingTexts texts, UpcomingItem next) {
    final later = data.items.skip(1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 138,
          child: Semantics(
            label: texts.semantics(next),
            child: HomeFaceBounce(
              onTap: _open,
              child: UpcomingHero(item: next, texts: texts),
            ),
          ),
        ),
        const SizedBox(width: NumerSpace.lg),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        const SizedBox(width: NumerSpace.lg),
        Expanded(child: _later(context, texts, later)),
      ],
    );
  }

  Widget _later(
    BuildContext context,
    UpcomingTexts texts,
    Iterable<UpcomingItem> later,
  ) {
    final style = context.text.label.copyWith(fontWeight: FontWeight.w400);
    if (later.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(texts.l10n.homeUpcomingNoneElse, style: style),
      );
    }
    final item = later.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texts.day(item), maxLines: 1, style: context.text.label),
        const SizedBox(height: NumerSpace.xs),
        UpcomingRow(
          item: item,
          texts: texts,
          gap: NumerSpace.sm,
          onOpen: onOpen,
          lines: 2,
        ),
        if (later.length > 1) ...[
          const SizedBox(height: 13),
          UpcomingMore(count: later.length - 1, texts: texts),
        ],
      ],
    );
  }
}
