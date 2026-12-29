import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/app/shell/notification_routing.dart';
import 'package:numer_app/app/shell/shell_hooks.dart';
import 'package:numer_app/app/shell/shell_tabs.dart';
import 'package:numer_app/app/shell/shell_tour.dart';
import 'package:numer_app/app/shell/tab_page.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/links/telegram_inbox.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';
import 'package:numer_app/shared/widgets/tab_place.dart';

// main navigation shell that hosts the bottom-tab pages
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.registry = moduleRegistry,
    this.openCourse = openCourseSheet,
    this.openedDay,
  });

  final List<ModuleDescriptor> registry;
  final void Function(BuildContext context, Course course) openCourse;
  final DateTime? openedDay;

  @override
  State<AppShell> createState() => _ShellState();
}

// keeps a tab page's state alive when the user switches between tabs
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({super.key, required this.child});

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

class _ShellState extends State<AppShell>
    with ShellHooks, ShellTour, SingleTickerProviderStateMixin {
  int _index = 0;
  bool _isLinkOpen = false;
  late final PageController _pageController;
  late final AnimationController _arrival;
  final _homeMenu = HomeMenuLink();
  List<ShellTab> _tabs = const [];

  // with those the bar does not show
  List<ShellTab> _available = const [];

  // the event the events tab has to show
  ModuleItem? _moduleItem;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _index);
    _arrival = AnimationController(
      vsync: this,
      duration: NumerMotion.fast,
      value: 1,
    );
    NotificationTaps.instance.addListener(_openTappedNotification);
    InviteInbox.instance.addListener(_openLink);
    TelegramInbox.instance.addListener(_openLink);
    // a tap that launched the app is waiting before the tabs exist
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openTappedNotification();
    });
  }

  @override
  void dispose() {
    NotificationTaps.instance.removeListener(_openTappedNotification);
    InviteInbox.instance.removeListener(_openLink);
    TelegramInbox.instance.removeListener(_openLink);
    _pageController.dispose();
    _arrival.dispose();
    _homeMenu.dispose();
    streakFlight.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    if (!MediaQuery.disableAnimationsOf(context)) _arrival.forward(from: 0);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(index);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.jumpToPage(index);
    });
  }

  void _selectDestination(ShellDestination destination) {
    bool isIt(ShellTab tab) => tab.destination == destination;
    final index = _tabs.indexWhere(isIt);
    if (index >= 0) return _onTabSelected(index);
    // whatever falls back on home falls back on the first tab without it
    if (destination == ShellDestination.home) return _onTabSelected(0);
    final hidden = _available.where(isIt).firstOrNull;
    if (hidden != null) openTabPage(context, hidden);
  }

  // a module is never open twice, the one in the bar is shown instead
  void _openModule(
    BuildContext context,
    ModuleDescriptor module, {
    String? item,
  }) {
    final index = _tabs.indexWhere((tab) => tab.moduleId == module.id);
    if (index < 0) {
      unawaited(openModule(context, module, item: item));
      return;
    }
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route.isFirst);
    _onTabSelected(index);
    if (item == null) return;
    // the same one can be asked for again
    setState(() => _moduleItem = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _moduleItem = (moduleId: module.id, item: item));
      }
    });
  }

  @override
  void onPromptClosed() {
    _openTappedNotification();
    unawaited(_openLink());
  }

  // links wait for the tour, prompts and each other
  Future<void> _openLink() async {
    if (!mounted || !isSettled || isPromptOpen || _isLinkOpen) return;
    final uid = context.read<AuthController>().currentUser?.uid;
    if (uid == null) return;
    final code = TelegramInbox.instance.take();
    if (code != null) {
      final visible = visibleModules(
        ModuleSection.campus,
        context.read<AppConfigService>(),
        uid,
        registry: widget.registry,
      );
      if (visible.any((module) => module.id == eventsModule.id)) {
        _isLinkOpen = true;
        await showTelegramOffer(context, uid, code);
        _isLinkOpen = false;
        return _openLink();
      }
    }
    final token = InviteInbox.instance.take();
    if (token == null) return;
    _isLinkOpen = true;
    final outcome = await showJoinInviteSheet(
      context,
      token,
      onLateJoin: () {
        if (mounted) showJoined(context);
      },
    );
    if (!mounted) return;
    if (outcome != null) showInvitedGroup(context, _selectDestination);
    _isLinkOpen = false;
    unawaited(_openLink());
  }

  @override
  bool get canStartTour =>
      _tabs.isNotEmpty && _tabs[_index].destination == ShellDestination.home;

  @override
  void showHome() => _selectDestination(ShellDestination.home);

  void _openTappedNotification() {
    // a prompt keeps the tap queued, routing would close it unanswered
    if (!mounted || _tabs.isEmpty || isPromptOpen) return;
    final payload = NotificationTaps.instance.take();
    if (payload == null) return;
    interruptTour();
    final config = context.read<AppConfigService>();
    final uid = context.read<AuthController>().currentUser?.uid ?? '';
    final owner = payload.args['uid'];
    final isOwn = owner == null || owner == uid;
    routeNotification(
      context,
      isOwn ? payload : const NotificationPayload(routeTabHome),
      tabs: _available,
      select: _selectDestination,
      open: _openModule,
      visible: [
        for (final section in ModuleSection.values)
          ...visibleModules(section, config, uid, registry: widget.registry),
      ],
      registry: widget.registry,
    );
  }

  // the selected tab can move to another place or disappear
  void _followTabs(List<ShellTab> tabs) {
    if (_tabs.isEmpty) return;
    final selected = _tabs[_index].id;
    final index = tabs.indexWhere((tab) => tab.id == selected);
    if (index == _index) return;
    _index = index < 0 ? 0 : index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.jumpToPage(_index);
    });
  }

  @override
  Widget build(BuildContext context) {
    _available = buildShellTabs(
      context,
      registry: widget.registry,
      onSelect: _selectDestination,
      open: _openModule,
      moduleItem: _moduleItem,
    );
    final tabs = chosenTabs(context.watch<TabOrder>(), _available);
    _followTabs(tabs);
    _tabs = tabs;
    return MultiProvider(
      providers: [
        ListenableProvider<HomeTourGate>.value(value: tourGate),
        ListenableProvider<HomeMenuLink>.value(value: _homeMenu),
      ],
      child: withTour(
        StreakOpening(
          flight: streakFlight,
          day: canShowStreak ? widget.openedDay : null,
          uid: context.select<AuthController, String?>(
            (auth) => auth.currentUser?.uid,
          ),
          child: Stack(
            children: [
              // a tab is built only once it is shown, a session ends without any
              const AutoFinishWatcher(),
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
                  child: HomeMenuBarDim(link: _homeMenu, child: _bar(tabs)),
                ),
              ),
            ],
          ),
        ),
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
      for (final (index, tab) in tabs.indexed)
        _KeepAlivePage(
          key: ValueKey(tab.id),
          // stars and characters stand still behind the other tabs
          child: TickerMode(
            enabled: index == _index,
            child: TabPlace(index: index, child: tab.builder(context)),
          ),
        ),
    ];
    return FadeTransition(
      opacity: _arrival,
      child: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: pages,
      ),
    );
  }
}
