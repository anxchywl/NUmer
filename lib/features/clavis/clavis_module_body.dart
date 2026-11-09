import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:piano_room_feature/piano_room_feature.dart';
import 'package:piano_room_feature/piano_room_remote.dart';
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/id_token_provider.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'clavis_booking_sync.dart';
import 'clavis_opening_reminder.dart';

typedef ClavisRemoteBuilder =
    PianoRoomRemote Function(Uri baseUri, String uid, ModuleSession session);

PianoRoomRemote _buildRemote(Uri baseUri, String uid, ModuleSession session) =>
    PianoRoomRemote(
      baseUri: baseUri,
      idToken: session.idTokenFor(uid),
      onSessionExpired: () => session.renewFor(uid),
      studentId: uid,
    );

class ClavisModuleBody extends StatefulWidget {
  const ClavisModuleBody({super.key, this.remoteBuilder = _buildRemote});

  final ClavisRemoteBuilder remoteBuilder;

  @override
  State<ClavisModuleBody> createState() => _ClavisModuleBodyState();
}

class _ClavisModuleBodyState extends State<ClavisModuleBody> {
  String? _uid;
  PianoRoomRemote? _remote;
  Future<void>? _clock;
  late final ModuleSession _session;
  late final UpcomingStore _upcoming;
  late ClavisBookingSync _sync;
  ClavisOpeningReminder? _opening;

  // built once, so a rebuild cannot swap what the controller was made from
  @override
  void initState() {
    super.initState();
    _session = context.read<ModuleSession>();
    _upcoming = context.read<UpcomingStore>();
    final uid = context.read<AuthController>().currentUser?.uid;
    final baseUrl = context.read<AppConfigService>().moduleBaseUrl('clavis');
    if (uid == null || baseUrl == null) return;
    final remote = _keepingDeviceZone(
      () => widget.remoteBuilder(baseUrl, uid, _session),
    );
    _uid = uid;
    _remote = remote;
    // the first week shown depends on the time, a failure is the feature's to report
    _clock = remote.repository.synchronizeClock().catchError(
      (_) {},
      test: (error) => error is PianoRoomFailure || error is SignedOutException,
    );
  }

  // the package reloads the zone database, which resets the local zone to utc
  T _keepingDeviceZone<T>(T Function() build) {
    final zone = tz.timeZoneDatabase.isInitialized ? tz.local : null;
    final built = build();
    if (zone != null) tz.setLocalLocation(zone);
    return built;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = _uid;
    final remote = _remote;
    if (uid == null || remote == null) return;
    final l10n = AppLocalizations.of(context)!;
    // the sync outlives this state, so it must not hold the context
    final session = _session;
    final setting = context.read<CampusReminderSetting>();
    _sync = ClavisBookingSync(
      uid: uid,
      isAccountCurrent: () => session.isCurrent(uid),
      remindersOn: () => setting.isOn(uid),
      store: _upcoming,
      title: l10n.moduleClavisTitle,
      reminderBody: l10n.clavisReminderBody,
      eveningBody: l10n.clavisReminderBodyTomorrow,
      localeName: l10n.localeName,
      reportError: context.read<CrashReporter>().recordError,
      now: remote.now,
    );
    // made once, the words are only read when the bell is turned on
    _opening ??= ClavisOpeningReminder(
      uid: uid,
      isAccountCurrent: () => session.isCurrent(uid),
      setting: setting,
      title: l10n.moduleClavisTitle,
      body: l10n.clavisOpeningBody,
      firstOpening: () => _nextOpening(remote),
      askPermission: context
          .read<NotificationPermission?>()
          ?.requestIfUndecided,
      reportError: context.read<CrashReporter>().recordError,
    );
  }

  static DateTime _nextOpening(PianoRoomRemote remote) {
    final policy = remote.policy;
    final now = remote.now();
    return policy.nextOpening(now) ??
        policy.opensAt(policy.shiftDays(policy.mondayOf(now), 14));
  }

  @override
  void dispose() {
    _opening?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remote = _remote;
    if (remote == null) return const SizedBox.shrink();
    return FutureBuilder<void>(
      future: _clock,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return NumerScrollPage(
            title: NumerFittedTitle(
              AppLocalizations.of(context)!.moduleClavisTitle,
            ),
            slivers: const [SliverToBoxAdapter(child: NumerSkeleton(rows: 6))],
          );
        }
        return PianoRoomFeature(
          session: remote.session,
          repository: remote.repository,
          policy: remote.policy,
          now: remote.now,
          onBooked: _sync.booked,
          onReleased: _sync.released,
          onWeekLoaded: _sync.weekLoaded,
          isOpeningReminderOn: _opening,
          onOpeningReminderChanged: _opening?.set,
        );
      },
    );
  }
}
