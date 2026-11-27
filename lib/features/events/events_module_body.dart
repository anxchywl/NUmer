import 'package:events_feature/app.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/links/open_outside.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'events_reminders.dart';
import 'events_telegram_link.dart';

class EventsModuleBody extends StatefulWidget {
  const EventsModuleBody({super.key, this.initialEventToken});

  final String? initialEventToken;

  @override
  State<EventsModuleBody> createState() => _EventsModuleBodyState();
}

class _EventsModuleBodyState extends State<EventsModuleBody> {
  EventsHostSession? _host;
  late final Uri _baseUrl;
  late final ModuleSession _session;
  late final UpcomingStore _store;
  UpcomingEventsReminders? _reminders;

  @override
  void initState() {
    super.initState();
    _session = context.read<ModuleSession>();
    _store = context.read<UpcomingStore>();
    final uid = _session.currentUid;
    final baseUrl = context.read<AppConfigService>().moduleBaseUrl('events');
    if (uid == null || baseUrl == null) return;
    _baseUrl = baseUrl;
    final session = _session;
    _host = EventsHostSession(
      idToken: session.idTokenFor(uid),
      accountId: uid,
      onSessionExpired: () => session.renewFor(uid),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = _host?.accountId;
    if (uid == null) return;
    final l10n = AppLocalizations.of(context)!;
    final session = _session;
    final setting = context.read<CampusReminderSetting>();
    final reminders = _reminders ??= UpcomingEventsReminders(
      uid: uid,
      isAccountCurrent: () => session.isCurrent(uid),
      remindersOn: () => setting.remindsOfEvents(uid),
      onTelegramReminding: (isOn) => setting.leaveEventsToTelegram(uid, isOn),
      store: _store,
      l10n: l10n,
    );
    reminders.l10n = l10n;
  }

  @override
  Widget build(BuildContext context) {
    final host = _host;
    if (host == null) return const SizedBox.shrink();
    return EventsFeature(
      session: host,
      baseUrl: _baseUrl,
      reminders: _reminders,
      initialEventToken: widget.initialEventToken,
      openLink: openOutside,
      accountAction: const EventsTelegramLink(),
    );
  }
}
