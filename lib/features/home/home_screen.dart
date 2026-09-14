import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/news/news.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';
import 'package:numer_app/shared/widgets/tab_place.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

import 'faces/home_face.dart';
import 'gallery/home_floater.dart';
import 'gallery/home_gallery_sheet.dart';
import 'grid/home_grid_announcer.dart';
import 'grid/home_grid_controller.dart';
import 'grid/home_grid_packing.dart';
import 'grid/home_grid_view.dart';
import 'grid/home_grid_viewport.dart';
import 'grid/home_layout_store.dart';
import 'grid/home_tile_surface.dart';
import 'grid/home_widget.dart';
import 'header/home_header.dart';
import 'header/home_header_layout.dart';
import 'header/home_streak_reveal.dart';
import 'header/studied_today.dart';
import 'home_anchors.dart';
import 'home_backdrop.dart';
import 'home_banners.dart';
import 'home_dim.dart';
import 'home_menu_link.dart';
import 'tour/home_tour_runner.dart';

const _maxGridWidth = 460.0;

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.actions,
    this.faceBuilder,
    this.previewBuilder,
    this.studiedOn = localStudiedOn,
    this.clock = DateTime.now,
  });

  final HomeActions actions;

  // stand-ins for the real faces in tests
  final HomeFaceBuilder? faceBuilder;
  final HomeFaceBuilder? previewBuilder;
  final bool Function(DateTime day) studiedOn;
  final DateTime Function() clock;

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, HomeTourRunner {
  final _viewport = HomeGridViewport();
  late final HomeGridController _grid;
  late final HomeFloater _floater;
  late final _streak = HomeStreakReveal(this);
  @override
  late final HomeAnchors anchors;
  late final StreamSubscription<HomeGridEvent> _events;
  late HomeFaceBuilder _face;
  late HomeActions _faceActions;
  HomeMenuLink? _menuLink;
  ScrollPosition? _tabs;
  int _place = 0;

  Set<HomeWidgetKind> get _hidden => {
    if (widget.actions.openGpa == null) HomeWidgetKind.gpa,
  };

  @override
  void initState() {
    super.initState();
    _grid = HomeGridController(
      vsync: this,
      store: context.read<HomeLayoutStore>(),
      viewport: _viewport,
    );
    _floater = HomeFloater(_grid);
    anchors = HomeAnchors(_grid);
    _renewFaces();
    _menuLink = context.read<HomeMenuLink?>();
    _events = _grid.events.listen((event) {
      if (mounted) announceHomeEvent(context, _grid, event);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _menuLink?.attach(_grid);
      context.read<FeedRepository>().refresh();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final place = TabPlace.maybeOf(context) ?? 0;
    if (place != _place) {
      _place = place;
      // the pager follows the new order after this frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onTabsMoved();
      });
    }
    final tabs = Scrollable.maybeOf(context, axis: Axis.horizontal)?.position;
    if (tabs == _tabs) return;
    _tabs?.removeListener(_onTabsMoved);
    _tabs = tabs?..addListener(_onTabsMoved);
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // the shell brings new actions with every tab, the faces care only for what they offer
    if (!oldWidget.actions.offersTheSame(widget.actions)) _renewFaces();
  }

  @override
  void dispose() {
    _tabs?.removeListener(_onTabsMoved);
    _events.cancel();
    _menuLink?.detach();
    _streak.dispose();
    _floater.dispose();
    _grid.dispose();
    _viewport.dispose();
    super.dispose();
  }

  // home stays alive behind the other tabs
  void _onTabsMoved() {
    final tabs = _tabs;
    if (tabs == null || !tabs.hasPixels || !tabs.hasViewportDimension) return;
    _grid.setVisible(_distance(tabs) < tabs.viewportDimension);
    if (isTabInFront) _streak.settle();
  }

  @override
  bool get isTabInFront {
    final tabs = _tabs;
    if (tabs == null || !tabs.hasPixels || !tabs.hasViewportDimension) {
      return true;
    }
    return _distance(tabs) < 1;
  }

  double _distance(ScrollPosition tabs) =>
      (tabs.pixels - _place * tabs.viewportDimension).abs();

  // a new function tells the tiles to build their faces again
  void _renewFaces() {
    _faceActions = HomeActions.latest(() => widget.actions);
    _face = (kind, size) =>
        widget.faceBuilder?.call(kind, size) ??
        HomeFace(kind: kind, size: size, actions: _faceActions);
  }

  Widget _buildPreview(HomeWidgetKind kind, HomeWidgetSize size) =>
      widget.previewBuilder?.call(kind, size) ??
      HomeFacePreview(kind: kind, size: size);

  Future<void> _pull() => Future.wait([
    context.read<SyncService>().syncNow(force: true),
    context.read<FeedRepository>().refresh(force: true),
  ]);

  @override
  Future<void> openGallery() {
    _grid.closeMenu();
    return showHomeGallery(
      context,
      controller: _grid,
      floater: _floater,
      hidden: _hidden,
      previewBuilder: _buildPreview,
    );
  }

  void _stepBack() {
    if (tour.isRunning) return tour.skip();
    _grid.isMenuOpen ? _grid.closeMenu() : _grid.leaveEdit();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthController, String>(
      (auth) => auth.currentUser?.uid ?? '',
    );
    followTourAccount(uid);
    _grid.bind(
      uid: uid,
      hidden: _hidden,
      reduced: MediaQuery.disableAnimationsOf(context),
    );
    _streak.follow(
      context.select<AppState, int>((state) => state.streakCount),
      isSeen: isTabInFront && (ModalRoute.isCurrentOf(context) ?? true),
      reduced: MediaQuery.disableAnimationsOf(context),
    );
    return Scaffold(
      body: ListenableBuilder(
        listenable: _grid,
        builder: (context, child) => PopScope(
          canPop: !_grid.isEditing && !_grid.isMenuOpen && !tour.isRunning,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _stepBack();
          },
          child: child!,
        ),
        child: ListenableBuilder(
          listenable: _streak.changes,
          builder: (context, _) => LayoutBuilder(builder: _page),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, BoxConstraints box) {
    final layout = HomeHeaderLayout.of(context, streak: _streak.shown);
    final gridWidth = min(box.maxWidth - HomeGrid.side * 2, _maxGridWidth);
    final sideInset = (box.maxWidth - gridWidth) / 2;
    final clearance = tabBarClearance(context);
    _viewport
      ..scale = gridWidth / HomeGrid.width
      ..topEdgeAt = layout.extentAt
      ..bottomEdge = box.maxHeight - clearance;
    return HomeTileScale(
      scale: _viewport.scale,
      child: NotificationListener<ScrollStartNotification>(
        onNotification: (start) {
          if (start.dragDetails != null) _grid.closeMenu();
          return false;
        },
        child: RefreshIndicator(
          // starts below the header
          edgeOffset: layout.maxExtent,
          onRefresh: _pull,
          child: CustomScrollView(
            controller: _viewport.scroll,
            physics: tour.isRunning
                ? const NeverScrollableScrollPhysics()
                : const AlwaysScrollableScrollPhysics(),
            slivers: [
              HomeHeader(
                controller: _grid,
                anchors: anchors,
                layout: layout,
                sideInset: sideInset,
                streakCount: _streak.count,
                studiedOn: widget.studiedOn,
                clock: widget.clock,
                onAdd: tour.isRunning ? addFromTour : openGallery,
              ),
              SliverToBoxAdapter(
                child: HomeDimArea(
                  child: Stack(
                    children: [
                      EntranceReveal.tile(
                        order: 0,
                        child: HomeBanners(
                          sideInset: sideInset,
                          allowsPrompts: isTourSettled,
                        ),
                      ),
                      Positioned.fill(child: HomeDim(controller: _grid)),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: HomeBackdrop(
                  controller: _grid,
                  child: HomeGridView(
                    controller: _grid,
                    faceBuilder: _face,
                    sideInset: sideInset,
                  ),
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: HomeBackdrop(
                  controller: _grid,
                  child: EntranceReveal.tile(
                    order: _grid.tiles.length,
                    child: _tail(context, clearance),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tail(BuildContext context, double clearance) => Padding(
    padding: EdgeInsets.only(top: NumerSpace.xl, bottom: clearance),
    child: Align(
      alignment: Alignment.topCenter,
      child: ListenableBuilder(
        listenable: _grid,
        builder: (context, _) {
          // under the dim a touch belongs to the page around it
          final isOff = _grid.isEditing || _grid.isMenuOpen;
          return IgnorePointer(
            ignoring: isOff,
            child: ExcludeFocus(
              excluding: isOff,
              child: Visibility(
                visible: !_grid.isEditing,
                maintainState: true,
                maintainAnimation: true,
                maintainSize: true,
                child: TextButton(
                  onPressed: _grid.enterEdit,
                  child: Text(AppLocalizations.of(context)!.homeEdit),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
