import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../grid/home_widget.dart';
import '../face_text.dart';
import '../home_face_frame.dart';
import 'news_card_stack.dart';
import 'news_face_data.dart';

const double _target = 48;

class NewsFaceView extends StatelessWidget {
  const NewsFaceView({
    super.key,
    required this.size,
    required this.data,
    this.onOpenAll,
    this.onOpen,
    this.onDone,
  });

  final HomeWidgetSize size;
  final NewsFaceData data;
  final VoidCallback? onOpenAll;
  final ValueChanged<String>? onOpen;
  final ValueChanged<String>? onDone;

  bool get _isLarge => size == HomeWidgetSize.large;

  @override
  Widget build(BuildContext context) => HomeFaceFrame(
    size: size,
    onTap: onOpenAll,
    child: data.unread.isEmpty
        ? _Message(status: data.status)
        : Semantics(
            // every text sits in a card that is a button of its own
            label: AppLocalizations.of(context)!.homeNewsSeeAll,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                NumerSpace.lg,
                NumerSpace.lg,
                NumerSpace.lg,
                _isLarge ? NumerSpace.md : NumerSpace.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: NewsCardStack(
                      items: data.unread,
                      radius: _isLarge ? NumerRadius.xl : NumerRadius.lg,
                      cardBuilder: _card,
                    ),
                  ),
                  if (_isLarge) _seeAll(context),
                ],
              ),
            ),
          ),
  );

  Widget _card(NewsFaceItem item) => _Card(
    key: ValueKey(item.id),
    size: size,
    item: item,
    count: data.unread.length,
    staleLine: data.staleLine,
    onOpen: onOpen == null ? null : () => onOpen!(item.id),
    onDone: onDone == null ? null : () => onDone!(item.id),
  );

  // readers have the tile itself for this
  Widget _seeAll(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: HomeFaceBounce(
      onTap: onOpenAll,
      child: SizedBox(
        height: _target,
        child: Align(
          widthFactor: 1,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            AppLocalizations.of(context)!.homeNewsSeeAll,
            style: context.text.labelStrong.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.status});

  final NewsFaceStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (status) {
      NewsFaceStatus.empty => l10n.newsEmpty,
      NewsFaceStatus.failed => l10n.newsLoadError,
      NewsFaceStatus.caughtUp => l10n.homeNewsCaughtUp,
      NewsFaceStatus.loading || NewsFaceStatus.unread => null,
    };
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FaceName(l10n.newsTitle, context.text.label),
          if (message != null)
            Expanded(
              child: FaceBlock(child: Text(message, style: context.text.item)),
            ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.size,
    required this.item,
    required this.count,
    required this.staleLine,
    required this.onOpen,
    required this.onDone,
  });

  final HomeWidgetSize size;
  final NewsFaceItem item;
  final int count;
  final String? staleLine;
  final VoidCallback? onOpen;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isSmall = size == HomeWidgetSize.small;
    return Stack(
      children: [
        Positioned.fill(
          child: NumerPressable(
            onTap: onOpen,
            child: Padding(
              padding: switch (size) {
                HomeWidgetSize.small => const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: NumerSpace.md,
                ),
                HomeWidgetSize.medium => const EdgeInsets.symmetric(
                  horizontal: NumerSpace.lg,
                  vertical: 14,
                ),
                HomeWidgetSize.large => const EdgeInsets.fromLTRB(
                  20,
                  NumerSpace.lg,
                  20,
                  20,
                ),
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: isSmall ? 0 : 80),
                    child: FaceLine(
                      staleLine ?? l10n.homeNewsNew(count),
                      context.text.label,
                    ),
                  ),
                  const SizedBox(height: NumerSpace.xs),
                  Expanded(child: FaceBlock(child: _text(context))),
                ],
              ),
            ),
          ),
        ),
        if (!isSmall)
          PositionedDirectional(top: 0, end: 0, child: _done(context, l10n)),
      ],
    );
  }

  Widget _text(BuildContext context) {
    final text = context.text;
    final quiet = text.label.copyWith(fontWeight: FontWeight.w400);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (size) {
        HomeWidgetSize.small => [
          FaceName(item.title, text.itemStrong, maxLines: 3),
          FaceLine(item.shortMeta, quiet),
        ],
        HomeWidgetSize.medium => [
          FaceName(item.title, text.itemStrong, maxLines: 2),
          FaceLine(item.meta, quiet),
        ],
        HomeWidgetSize.large => [
          FaceLine(item.meta, quiet),
          const SizedBox(height: NumerSpace.xs),
          FaceName(item.title, text.figureSmall, maxLines: 3),
          if (item.body.isNotEmpty) ...[
            const SizedBox(height: NumerSpace.sm),
            FaceName(
              item.body,
              text.item.copyWith(
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              maxLines: 3,
            ),
          ],
        ],
      },
    );
  }

  Widget _done(BuildContext context, AppLocalizations l10n) => NumerPressable(
    onTap: onDone,
    semanticLabel: l10n.homeNewsMarkRead(item.title),
    child: Container(
      height: _target,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
      child: Text(
        l10n.done,
        style: context.text.itemStrong.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ),
  );
}
