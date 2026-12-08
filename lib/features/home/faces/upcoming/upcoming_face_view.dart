import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import '../home_face_frame.dart';
import 'upcoming_face_data.dart';
import 'upcoming_large.dart';
import 'upcoming_parts.dart';
import 'upcoming_texts.dart';
import 'upcoming_week.dart';

class UpcomingFaceView extends StatelessWidget {
  const UpcomingFaceView({
    super.key,
    required this.data,
    required this.size,
    this.onOpen,
    this.onBrowse,
    this.browseLabel,
  });

  final UpcomingFaceData data;
  final HomeWidgetSize size;
  final ValueChanged<UpcomingItem>? onOpen;

  // null while there is no module to find something in
  final VoidCallback? onBrowse;
  final String? browseLabel;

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
      semanticLabel: next != null
          ? size == HomeWidgetSize.small
                ? texts.semantics(next)
                : null
          : [
              texts.l10n.homeUpcomingNone,
              if (onBrowse != null) ?browseLabel,
            ].join(', '),
      child: switch (size) {
        HomeWidgetSize.small => Padding(
          padding: const EdgeInsets.all(NumerSpace.lg),
          child: next == null
              ? _empty(context, texts)
              : UpcomingHero(item: next, texts: texts),
        ),
        HomeWidgetSize.medium => Padding(
          padding: const EdgeInsets.all(NumerSpace.lg),
          child: next == null
              ? _empty(context, texts)
              : _medium(context, texts, next),
        ),
        HomeWidgetSize.large => UpcomingLarge(texts: texts, onOpen: onOpen),
      },
    );
  }

  // the whole tile leads to the module, there is no button for it
  Widget _empty(BuildContext context, UpcomingTexts texts) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Center(
          child: Text(
            texts.l10n.homeUpcomingNone,
            maxLines: 3,
            textAlign: TextAlign.center,
            style: context.text.heading,
          ),
        ),
      ),
      if (size == HomeWidgetSize.medium) ...[
        // as much as above, so the words stand midway between the edge and the days
        const SizedBox(height: NumerSpace.lg),
        UpcomingWeek(texts: texts),
      ],
    ],
  );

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
