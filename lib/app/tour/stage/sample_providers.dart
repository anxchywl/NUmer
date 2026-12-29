import 'package:flutter/material.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/app_icon/app_icon.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tour_stop.dart';
import 'sample_groups.dart';
import 'sample_state.dart';

class TourProviders extends StatelessWidget {
  const TourProviders({
    super.key,
    required this.state,
    required this.modules,
    required this.hasGpa,
    required this.now,
    required this.child,
  });

  final TourState state;
  final List<ModuleDescriptor> modules;
  final bool hasGpa;
  final DateTime now;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context)!;
    final prefs = TourPreferences();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: state),
        ChangeNotifierProvider<AuthController>(create: (_) => TourAuth()),
        ChangeNotifierProvider<SyncService>(create: (_) => TourSync()),
        ChangeNotifierProvider<HomeLayoutStore>(
          create: (_) => _TourLayout(prefs),
        ),
        ChangeNotifierProvider<HomeTourGate>(create: (_) => HomeTourGate()),
        ChangeNotifierProvider<UpcomingStore>(
          create: (_) => _TourUpcoming(prefs, words, now, modules),
        ),
        ChangeNotifierProvider<GradesStore>(
          create: (_) => TourGrades(state.courses),
        ),
        Provider<HabitService>(
          create: (_) => TourHabits(words, now),
          dispose: (_, habits) => (habits as TourHabits).dispose(),
        ),
        Provider<GroupService>(
          create: (_) => TourGroups(words, now, state.courses),
        ),
        Provider<PublicProfileSource>(create: (_) => TourProfiles(words)),
        ChangeNotifierProvider<AppConfigService>(
          create: (_) => _TourConfig(prefs, {
            if (hasGpa) gpaFlag,
            for (final module in modules) module.flagId,
          }),
        ),
        ChangeNotifierProvider<TelegramLinks>(
          create: (_) => TelegramLinks(prefs),
        ),
        ChangeNotifierProvider<MarketplaceContacts>(
          create: (_) => MarketplaceContacts(prefs),
        ),
        ChangeNotifierProvider<CampusReminderSetting>(
          create: (context) => CampusReminderSetting(
            prefs,
            upcoming: context.read<UpcomingStore>(),
          ),
        ),
        ChangeNotifierProvider<AvatarMotion>(
          create: (_) => AvatarMotion(prefs),
        ),
        ChangeNotifierProvider<AppIcon>(create: (_) => AppIcon(prefs)),
        ChangeNotifierProvider<TabOrder>(create: (_) => TabOrder(prefs)),
        Provider<TabCatalog>.value(
          value: TabCatalog((context) => tourTabs(context, modules.isNotEmpty)),
        ),
      ],
      child: Consumer<AppState>(
        builder: (context, state, child) => Theme(
          data: NumerTheme.build(
            seed: state.accentColor,
            brightness: Theme.of(context).brightness,
          ).copyWith(platform: Theme.of(context).platform),
          child: child!,
        ),
        child: NumerLocalSheets(child: child),
      ),
    );
  }
}

// an unbacked adapter for read-only defaults in settings and the home grid
class TourPreferences implements SharedPreferences {
  @override
  bool? getBool(String key) => null;
  @override
  String? getString(String key) => null;
  @override
  List<String>? getStringList(String key) => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TourConfig extends AppConfigService {
  _TourConfig(SharedPreferences prefs, this.visible)
    : super(prefs: prefs, fetch: () async => null, build: 0);

  final Set<String> visible;

  @override
  bool isModuleVisible(String id, String uid) => visible.contains(id);

  @override
  Uri? moduleBaseUrl(String id) => visible.contains(id) ? Uri() : null;
}

class _TourLayout extends HomeLayoutStore {
  _TourLayout(super.prefs);

  // moved by the tour, kept only while it runs
  @override
  Future<void> reorder(String uid, List<int> ids) async {
    _shown = [for (final id in ids) _shown.firstWhere((tile) => tile.id == id)];
    notifyListeners();
  }

  @override
  List<HomePlacement> tiles(String uid) => _shown;

  List<HomePlacement> _shown = const [
    HomePlacement(
      id: 1,
      kind: HomeWidgetKind.today,
      size: HomeWidgetSize.small,
    ),
    HomePlacement(
      id: 2,
      kind: HomeWidgetKind.habits,
      size: HomeWidgetSize.small,
    ),
    HomePlacement(
      id: 3,
      kind: HomeWidgetKind.upcoming,
      size: HomeWidgetSize.medium,
    ),
    HomePlacement(
      id: 4,
      kind: HomeWidgetKind.week,
      size: HomeWidgetSize.medium,
    ),
  ];
}

class _TourUpcoming extends UpcomingStore {
  _TourUpcoming(super.prefs, this.words, this.now, this.modules)
    : super(cancelNotification: (_) async {});

  final AppLocalizations words;
  final DateTime now;
  final List<ModuleDescriptor> modules;

  @override
  List<UpcomingItem> upcoming(String uid) => [
    if (modules.any((module) => module.id == 'events'))
      UpcomingItem(
        id: 'tour-event',
        moduleId: 'events',
        kind: UpcomingKind.eventReminder,
        title: words.tourGames,
        startsAt: DateTime(now.year, now.month, now.day + 1, 19),
        route: '',
      ),
    if (modules.any((module) => module.id == 'clavis'))
      UpcomingItem(
        id: 'tour-piano',
        moduleId: 'clavis',
        kind: UpcomingKind.pianoBooking,
        title: words.moduleClavisTitle,
        startsAt: DateTime(now.year, now.month, now.day + 2, 17),
        route: '',
      ),
  ];
}
