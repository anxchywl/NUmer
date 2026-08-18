import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/shell/notification_routing.dart';
import 'package:numer_app/app/shell/shell_hooks.dart';
import 'package:numer_app/app/shell/shell_tabs.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';
import 'package:numer_app/shared/widgets/tab_swipe_lock.dart';

// main navigation shell that hosts the bottom-tab pages
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.registry = moduleRegistry,
    this.openCourse = openCourseSheet,
  });

  final List<ModuleDescriptor> registry;
  final void Function(BuildContext context, Course course) openCourse;

  @override
  State<AppShell> createState() => _ShellState();
}

// keeps a tab page's state alive when the user switches between tabs
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin<_KeepAlivePage> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

// holds the height of the bar in the scaffold, so a toast appears above it
class _TabBarSpace extends StatelessWidget {
  const _TabBarSpace();

  @override
  Widget build(BuildContext context) {
    // the keyboard covers the bar, the toast then sits right above the keyboard
    final hidden = MediaQuery.viewInsetsOf(context).bottom > 0;
    return SizedBox(height: hidden ? 0 : NumerTabBar.topOf(context));
  }
}

// the scaffold reports the bar as padding, tabs add it through tabBarClearance
class _RawSafeArea extends StatelessWidget {
  const _RawSafeArea({required this.bottom, required this.child});

  final double bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(bottom: bottom),
        viewPadding: media.viewPadding.copyWith(bottom: bottom),
      ),
      child: SafeArea(top: false, bottom: false, child: child),
    );
  }
}

class _ShellState extends State<AppShell> with ShellHooks {
  int _index = 0;
  late final PageController _pageController;
  final _swipeLock = TabSwipeLock();
  final _homeMenu = HomeMenuLink();
  List<ShellTab> _tabs = const [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _index);
    NotificationTaps.instance.addListener(_openTappedNotification);
    InviteInbox.instance.addListener(_openInvite);
    // a tap that launched the app is waiting before the tabs exist
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openTappedNotification(),
    );
  }

  @override
  void dispose() {
    NotificationTaps.instance.removeListener(_openTappedNotification);
    InviteInbox.instance.removeListener(_openInvite);
    _pageController.dispose();
    _swipeLock.dispose();
    _homeMenu.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (index == _index) return;
    final previousIndex = _index;
    setState(() => _index = index);
    final distance = (index - previousIndex).abs();
    if (_pageController.hasClients) {
      if (distance <= 1) {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      } else {
        // For non-adjacent tabs, switch directly to avoid scrolling through all pages.
        _pageController.jumpToPage(index);
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.jumpToPage(index);
    });
  }

  void _selectDestination(ShellDestination destination) {
    final index = _tabs.indexWhere((tab) => tab.destination == destination);
    if (index >= 0) _onTabSelected(index);
  }

  @override
  void onPromptClosed() {
    _openTappedNotification();
    unawaited(_openInvite());
  }

  // waits for the tour and the prompts, an open invite takes the next one itself
  Future<void> _openInvite() async {
    if (!mounted || !isSettled || isPromptOpen || isInviteOpen) return;
    final token = InviteInbox.instance.take();
    if (token == null) return;
    isInviteOpen = true;
    final outcome = await showJoinInviteSheet(
      context,
      token,
      onLateJoin: () {
        if (mounted) showJoined(context);
      },
    );
    if (!mounted) return;
    if (outcome != null) showInvitedGroup(context, outcome, _selectDestination);
    onInviteClosed();
    unawaited(_openInvite());
  }

  void _openTappedNotification() {
    // a prompt keeps the tap queued, routing would close it unanswered
    if (!mounted || _tabs.isEmpty || isPromptOpen) return;
    final payload = NotificationTaps.instance.take();
    if (payload == null) return;
    final config = context.read<AppConfigService>();
    final uid = context.read<AuthController>().currentUser?.uid ?? '';
    final owner = payload.args['uid'];
    final isOwn = owner == null || owner == uid;
    routeNotification(
      context,
      isOwn ? payload : const NotificationPayload(routeTabHome),
      tabs: _tabs,
      select: _selectDestination,
      visible: [
        for (final section in ModuleSection.values)
          ...visibleModules(section, config, uid, registry: widget.registry),
      ],
      registry: widget.registry,
    );
  }

  // the campus tab can disappear while it is selected
  void _leaveRemovedTab(int tabCount) {
    if (_index < tabCount) return;
    _index = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.jumpToPage(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs = buildShellTabs(
      context,
      registry: widget.registry,
      onSelect: _selectDestination,
    );
    _leaveRemovedTab(tabs.length);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TabSwipeLock>.value(value: _swipeLock),
        Provider<HomeTourGate>.value(value: tourGate),
        ListenableProvider<HomeMenuLink>.value(value: _homeMenu),
      ],
      child: Stack(
        children: [
          Scaffold(
            extendBody: true,
            bottomNavigationBar: const _TabBarSpace(),
            body: _RawSafeArea(
              bottom: MediaQuery.viewPaddingOf(context).bottom,
              child: _pages(context, tabs),
            ),
          ),
          // outside the scaffold, so the keyboard covers it instead of lifting it
          Align(
            alignment: Alignment.bottomCenter,
            child: EntranceReveal.bar(
              outlineRadius: NumerTabBar.height / 2,
              outlineMargin: NumerTabBar.marginOf(context),
              child: HomeMenuBarDim(link: _homeMenu, child: _bar(tabs)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(List<ShellTab> tabs) => NumerTabBar(
    currentIndex: _index,
    onTap: _onTabSelected,
    items: [
      for (final tab in tabs)
        NumerTabItem(
          label: tab.label,
          icon: tab.icon,
          selectedIcon: tab.selectedIcon,
        ),
    ],
  );

  Widget _pages(BuildContext context, List<ShellTab> tabs) {
    final pages = [
      for (final tab in tabs) _KeepAlivePage(child: tab.builder(context)),
    ];
    return ListenableBuilder(
      listenable: _swipeLock,
      builder: (context, _) => PageView(
        controller: _pageController,
        physics: _swipeLock.isLocked
            ? const NeverScrollableScrollPhysics()
            : const PageScrollPhysics(),
        onPageChanged: (index) {
          if (_index != index) setState(() => _index = index);
        },
        children: pages,
      ),
    );
  }
}
