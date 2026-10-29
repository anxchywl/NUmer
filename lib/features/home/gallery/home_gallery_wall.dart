import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../grid/home_grid_packing.dart';
import '../grid/home_tile_gesture.dart';
import '../grid/home_tile_surface.dart';
import '../grid/home_widget.dart';
import '../home_widget_labels.dart';

const _holdTime = Duration(milliseconds: 380);

const _wall = [
  (HomeWidgetKind.today, HomeWidgetSize.small),
  (HomeWidgetKind.habits, HomeWidgetSize.small),
  (HomeWidgetKind.upcoming, HomeWidgetSize.medium),
  (HomeWidgetKind.gpa, HomeWidgetSize.small),
  (HomeWidgetKind.group, HomeWidgetSize.small),
  (HomeWidgetKind.week, HomeWidgetSize.medium),
  (HomeWidgetKind.market, HomeWidgetSize.small),
];

typedef HomeWallItem = (HomeWidgetKind, HomeWidgetSize);

HomeWidgetSize homeWallSize(HomeWidgetKind kind) =>
    _wall.firstWhere((item) => item.$1 == kind).$2;

// pairs the small ones, a last one without a partner is shown medium
List<List<HomeWallItem>> homeWallRows(Set<HomeWidgetKind> hidden) {
  final rows = <List<HomeWallItem>>[];
  HomeWallItem? waiting;
  for (final item in _wall) {
    if (hidden.contains(item.$1)) continue;
    if (item.$2 != HomeWidgetSize.small) {
      rows.add([item]);
    } else if (waiting case final partner?) {
      rows.add([partner, item]);
      waiting = null;
    } else {
      waiting = item;
    }
  }
  if (waiting case (final kind, _)?) rows.add([(kind, HomeWidgetSize.medium)]);
  return rows;
}

typedef HomeWallHold =
    void Function(HomeWallItem item, PointerDownEvent down, Rect rect);

class HomeGalleryWall extends StatelessWidget {
  const HomeGalleryWall({
    super.key,
    required this.hidden,
    required this.onHome,
    required this.carried,
    required this.previewBuilder,
    required this.onOpen,
    required this.onHold,
    required this.topInset,
  });

  final Set<HomeWidgetKind> hidden;
  final Set<HomeWidgetKind> onHome;
  final HomeWidgetKind? carried;
  final HomeFaceBuilder previewBuilder;
  final ValueChanged<HomeWidgetKind> onOpen;
  final HomeWallHold onHold;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final rows = homeWallRows(hidden);
    final gap = HomeGrid.gap * HomeTileScale.of(context);
    return ListView.separated(
      padding: EdgeInsets.only(
        top: topInset,
        bottom: MediaQuery.paddingOf(context).bottom + NumerSpace.xl,
      ),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: NumerSpace.xl),
      itemBuilder: (context, index) => Center(
        child: SizedBox(
          width: HomeGrid.width * HomeTileScale.of(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, item) in rows[index].indexed) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(child: _item(item)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(HomeWallItem item) => _WallTile(
    item: item,
    isOnHome: onHome.contains(item.$1) && carried != item.$1,
    isCarried: carried == item.$1,
    previewBuilder: previewBuilder,
    onOpen: () => onOpen(item.$1),
    onHold: (down, rect) => onHold(item, down, rect),
  );
}

class _WallTile extends StatelessWidget {
  _WallTile({
    required this.item,
    required this.isOnHome,
    required this.isCarried,
    required this.previewBuilder,
    required this.onOpen,
    required this.onHold,
  }) : super(key: ValueKey(item.$1));

  final HomeWallItem item;
  final bool isOnHome;
  final bool isCarried;
  final HomeFaceBuilder previewBuilder;
  final VoidCallback onOpen;
  final void Function(PointerDownEvent, Rect) onHold;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (kind, size) = item;
    final name = homeWidgetName(l10n, kind);
    return NumerPressable(
      style: NumerPressStyle.tile,
      semanticLabel: [
        name,
        homeWidgetDescription(l10n, kind),
        if (isOnHome) l10n.homeOnHome,
      ].join(', '),
      onTap: onOpen,
      child: Column(
        children: [
          Builder(
            builder: (context) => _holdable(
              context,
              Visibility.maintain(
                visible: !isCarried,
                child: HomeTileSurface(
                  size: homeTileSize(size),
                  child: RepaintBoundary(
                    child: IgnorePointer(
                      child: HomeFaceBox(
                        size: size,
                        child: previewBuilder(kind, size),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: NumerSpace.sm),
          Text(
            name,
            textAlign: TextAlign.center,
            style: context.text.labelStrong,
          ),
          if (isOnHome)
            Text(
              l10n.homeOnHome,
              textAlign: TextAlign.center,
              style: context.text.label,
            ),
        ],
      ),
    );
  }

  Widget _holdable(BuildContext context, Widget child) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {
      HomeTileRecognizer:
          GestureRecognizerFactoryWithHandlers<HomeTileRecognizer>(
            () => HomeTileRecognizer(debugOwner: this),
            (recognizer) => recognizer
              ..holdTime = _holdTime
              ..onHold = (down) {
                final box = context.findRenderObject()! as RenderBox;
                onHold(down, box.localToGlobal(Offset.zero) & box.size);
              },
          ),
    },
    child: child,
  );
}
