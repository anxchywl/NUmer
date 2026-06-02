# P5-01a: Notification taps open the right screen

**Recommended model:** sonnet   **Effort:** high
**Risk:** med   **Est.:** 5 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P3-05, P4-11, P4-14

## Goal
A tapped notification, local or push, opens the screen it is about, whether the app was in
the foreground, in the background or not running. Today a tap only prints its payload, so
every reminder lands on whatever screen was last open.

## Read first
- `AGENTS.md`, `docs/DESIGN.md` sections 3.1 and 3.3
- `docs/numer2/DECISIONS.md` D-40, D-42 (Reminders), D-43 (Notifications)
- `lib/core/notifications/notifications.dart` (whole file, 257 lines)
- `lib/core/notifications/recording_notification_service.dart:55-90` and `:225-250`
- `lib/features/auth/data/auth_service.dart:265-300` (`_registerPushToken`) and `:620-655`
  (`_listenForPendingNudges`)
- `lib/app/bootstrap.dart:200-220`, `lib/app/numer_app.dart:62-77`, `lib/app/routes.dart`
- `lib/app/shell/app_shell.dart`, `lib/app/shell/shell_tabs.dart`,
  `lib/app/modules/module_registry.dart`, `lib/app/modules/open_module.dart`
- `lib/features/clavis/clavis_booking_sync.dart`, `lib/features/events/events_reminders.dart`,
  `lib/features/events/events_feed_link.dart`
- `lib/app/app_state.dart:1894-1901` and `:1929-2020`
- `functions/src/nudges/send_nudge.ts:195-212`

## Context
- Line numbers are from `main` at `9eded3e`.
- Notifications sent today, by source:

  | Source | Call | Category (P5-01b) | Route after this task |
  |---|---|---|---|
  | timer finished, stopwatch auto-stop, daily and weekly goal | `AppState` -> `Notifs.scheduleOnce` / `showImmediate` (`app_state.dart:1939-2015`) | sessions | `/tab/study` |
  | live session notification (Android) | `RecordingNotifService` (`recording_notification_service.dart:239-245`, payload is the raw course id today) | sessions | `/tab/study` |
  | nudge, push while in the foreground | `auth_service.dart:289-296` | groups | `/tab/groups` |
  | nudge, Firestore listener | `auth_service.dart:633-646` | groups | `/tab/groups` |
  | nudge, push in the background or killed | system notification from `send_nudge.ts:199-210` | groups | `/tab/groups` |
  | piano booking reminder | `ClavisBookingSync` -> `scheduleReminder` | campus | `/module/clavis` |
  | event reminder | `UpcomingEventsReminders` -> `scheduleReminder` | campus | `/module/events` with `eventToken` |

  Habits and announcements send no notification today; adding one is a non-goal (D-43).
- Both `Notifs.init` (`notifications.dart:75-80`) and `RecordingNotifService.init`
  (`recording_notification_service.dart:68-70`) call `initialize` on the same
  `FlutterLocalNotificationsPlugin` singleton, in that order (`bootstrap.dart:218-219`). The
  second call passes no tap callback and replaces the first one. After this task only
  `Notifs.init` calls `initialize`.
- Payload format (D-43): a JSON object `{"route": "/...", "args": {"<key>": "<string>"}}`.
  Local notifications carry it as the plugin's `payload` string. Push messages carry it in
  `data` as two string fields, `route` and, when there are arguments, `args` holding the JSON
  object as a string (FCM data values are strings). A payload that is not this shape (the old
  raw course id, a missing route, a route not starting with `/`) decodes to `null` and the tap
  just opens the app.
- Routes the app resolves, all on the root navigator:
  - `/tab/home`, `/tab/habits`, `/tab/study`, `/tab/groups`, `/tab/campus`: pop to the shell
    (`popUntil(isFirst)`), then select that tab; a tab that is not in the bar (Campus with
    no visible campus module) selects Home.
  - `/module/<id>`: if a module with that id is visible for the signed-in user
    (`visibleModules` for both sections), pop to the shell and open it; when the top route is
    already named `/module/<id>`, do nothing. `/module/events` with an `eventToken` argument
    opens the event (the push of `openEventFromFeed`, `events_feed_link.dart:23-29`). A module
    that is not visible selects its section's tab (Study or Campus), else Home.
  - anything else: nothing.
- Entry paths: foreground and background taps of local notifications arrive in
  `onDidReceiveNotificationResponse`; a cold start from a local notification is
  `getNotificationAppLaunchDetails()` with `didNotificationLaunchApp`; a background push tap is
  `FirebaseMessaging.onMessageOpenedApp`; a cold start from a push is
  `FirebaseMessaging.instance.getInitialMessage()`. All four feed one queue in `core`; the
  shell takes from it once it is mounted (it exists only while signed in, `auth_gate.dart:191`),
  and an account change clears it.
- `app_state.dart` (2743), `auth_service.dart` (665) and `recording_notification_service.dart`
  (545) are in `scripts/file_size_baseline.txt`: none may grow, and each that shrinks lowers
  its entry in the same commit. `AppState` is frozen: no new state in it.

## Steps
1. `lib/core/notifications/notification_payload.dart`: `@immutable class
   NotificationPayload { const NotificationPayload(this.route, [this.args = const {}]); final
   String route; final Map<String, String> args; String encode(); static NotificationPayload?
   decode(String? raw); static NotificationPayload? fromPushData(Map<String, dynamic> data); }`
   per Context, with `==` and `hashCode`. Route constants in the same file: `routeTabHome`,
   `routeTabHabits`, `routeTabStudy`, `routeTabGroups`, `routeTabCampus`, and `String
   moduleRoute(String id) => '/module/$id'`.
2. `lib/core/notifications/notification_taps.dart`: `class NotificationTaps extends
   ChangeNotifier` with `static final instance`, `void add(NotificationPayload? payload)`
   (ignores null, keeps only the latest, notifies), `NotificationPayload? take()` (returns and
   clears), `void clear()`, and `void onLocalResponse(NotificationResponse response)` that adds
   `NotificationPayload.decode(response.payload)`.
3. `Notifs` (`notifications.dart`): pass `NotificationTaps.instance.onLocalResponse` as
   `onDidReceiveNotificationResponse` (replacing the `debugPrint` at lines 77-79); after
   `initialize`, read `getNotificationAppLaunchDetails()` and, when it launched the app, add
   its response. `scheduleOnce` and `showImmediate` gain `NotificationPayload? payload` and
   pass `payload?.encode()` to the plugin.
4. `RecordingNotifService.init`: replace its own `initialize` (lines 60-70) with `await
   Notifs.init();`, keep the channel creation; line 232 sends
   `const NotificationPayload(routeTabStudy).encode()`. Lower its baseline entry.
5. Push: `lib/core/notifications/push_taps.dart` with `Future<void> startPushTaps()` (listens
   to `onMessageOpenedApp` and adds `getInitialMessage()`, both through
   `NotificationPayload.fromPushData`) and `Future<void> showForegroundPush(RemoteMessage
   message, {required Future<String> Function() fallbackTitle})` (the body of
   `auth_service.dart:289-296`, now passing the push's payload). Call `startPushTaps()` in
   `bootstrap.dart` right after `Notifs.init()`. In `auth_service.dart` the `onMessage`
   listener calls `showForegroundPush`, and the nudge listener's `showImmediate` passes
   `const NotificationPayload(routeTabGroups)`. Lower its baseline entry.
6. Session notifications: move `_notificationId` (`app_state.dart:1894-1901`) unchanged to
   `lib/core/notifications/session_notification_ids.dart` as `int
   sessionNotificationId(String kind, String courseId)`; replace its six call sites; add
   `payload: const NotificationPayload(routeTabStudy)` to the four `Notifs` calls. The hash
   must stay identical so already scheduled timers still cancel. `app_state.dart` ends shorter
   than 2743; lower its entry.
7. Campus reminders: the `scheduleReminder` function type in `ClavisBookingSync` and
   `UpcomingEventsReminders` gains `NotificationPayload? payload`; Clavis passes
   `NotificationPayload(moduleRoute('clavis'))`, Events passes
   `NotificationPayload(moduleRoute('events'), {'eventToken': reminder.publicToken})`. Update
   their fakes in `test/features/clavis/clavis_fakes.dart` and
   `test/features/events/events_reminders_test.dart`.
8. Events: extract the push of `events_feed_link.dart:23-29` into `void
   openEventByToken(BuildContext context, String token)` in the same file, used by
   `openEventFromFeed`; export it from `events.dart`.
9. Router: `lib/app/shell/notification_routing.dart` with `bool routeNotification(
   BuildContext context, NotificationPayload payload, {required List<ShellTab> tabs, required
   void Function(ShellDestination) select, required List<ModuleDescriptor> visible})` per
   Context. In `_ShellState` (`app_shell.dart`): listen to `NotificationTaps.instance` in
   `initState`, take and route after the first frame and on every notification, remove the
   listener in `dispose`. `visible` is `visibleModules` of both sections with the current
   config and uid, as `shell_tabs.dart:45-49` builds it.
10. Account change: in `_AppRootState._handleAuthChanged` (`numer_app.dart:69-74`) call
    `NotificationTaps.instance.clear()` next to the `popUntil`.
11. `sendNudge` (`send_nudge.ts:206-211`): add `route: '/tab/groups'` to `data`. Extend the
    nudge emulator test (`functions/test/emulator/nudge_limits.test.ts` or the test that
    covers the send) only if it already inspects the payload; otherwise add a unit test of a
    small exported `nudgeData(groupId, senderId, targetUserId)` helper that builds `data`.
12. Tests:
    - `test/core/notifications/notification_payload_test.dart`: encode then decode is equal;
      `decode` of null, `''`, `'1700000000000_42'` (an old course id), `'{"args":{}}'`,
      `'{"route":"tab"}'` and a non-object JSON is null; `fromPushData` with and without
      `args`, and with `args` that is not a JSON object (null).
    - `test/core/notifications/notification_taps_test.dart`: `add(null)` does not notify;
      the latest of two adds wins; `take` clears; `onLocalResponse` decodes.
    - `test/app/shell/notification_routing_test.dart` with a fake tab list and descriptors:
      each `/tab/*` selects its tab and pops pushed routes; `/tab/campus` without Campus
      selects Home; a visible `/module/clavis` pushes `/module/clavis`; the same module already
      on top pushes nothing; a hidden campus module selects Campus or Home; `/module/events`
      with `eventToken` pushes `/module/events`; an unknown route does nothing.
    - `test/app/shell/app_shell_notification_test.dart`: a payload queued before the shell is
      built is routed after its first frame; one queued after is routed at once.
    - the existing `test/features/clavis/` and `test/features/events/` tests assert the payload
      of the scheduled reminder.
13. Run `./scripts/verify.sh`; run `cd functions && npm test`.
14. Manual matrix on a debug build (Android emulator; iOS simulator where it delivers
    notifications): for each of the three entry paths (foreground tap, background tap, cold
    start) and each route class (`/tab/study` from a 1-minute timer, `/tab/groups` from a
    nudge sent on the emulator suite or staging, `/module/clavis` and `/module/events` by
    scheduling a reminder with a start 61 or 31 minutes ahead), record where the app landed.
    Push paths need a real device with Google services; mark any cell you could not run as
    "not run" with the reason.

## Non-goals
- No new kind of notification (habits, announcements, new nudge types).
- No settings or categories (P5-01b).
- No change to the Live Activity (`ios/SessionLiveActivityExtension`).
- No notification actions or buttons.

## Constraints
- Offline-first contract: UI never writes Firestore.
- Import a feature only through its barrel. Direction is `features -> core -> shared`; `core`
  imports nothing from `features` or `app`, so routing lives in `lib/app/shell/`.
- Never change the notification id scheme: `UpcomingStore.notificationIdOf` and the session id
  hash stay as they are, or scheduled reminders can no longer be cancelled.
- Tests use `flutter_test` and hand-written fakes. No mocking package.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings, no debug prints, no commented-out code, no emoji. The `debugPrint` calls you touch in `Notifs.init` go; leave the others.
- Size (`AGENTS.md` "Size", D-33): every file you create or edit under `lib/`, `packages/*/lib` or `functions/src` stays under 400 lines, every function under about 60. A file listed in `scripts/file_size_baseline.txt` may only shrink. Never add a new path to the baseline.
- Catch only the specific failure you handle. Never catch broadly or swallow an error.
- Do not deploy, do not push, do not connect to any server or production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit (`docs/INFRASTRUCTURE.md` gets the payload format under Cloud Functions or Native platforms).

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0 and `cd functions && npm test` passes.
- [ ] The tests of step 12 exist and pass.
- [ ] Only `Notifs.init` calls `initialize` on the notifications plugin (`grep -rn "\.initialize(" lib`).
- [ ] The three baseline files shrank and their entries match.
- [ ] The report contains the matrix of step 14 (three entry paths by four route classes).
- [ ] No new comment breaks the comment rule; no debug prints or commented-out code (check the diff).

## User actions
- None for the app. The `sendNudge` change reaches users with the next functions deploy
  (`USER_ACTIONS.md` B-5 order); until then a nudge tap opens the app without changing tab.

## Deliverable
Branch `numer2/p5-01a-notification-taps`, one commit, message `feat: open the right screen from a notification` (subject line only). Do not push.
Report: files changed, test output, the matrix, the baseline entries before and after, user actions still pending.

## Stop and ask if
- `flutter_local_notifications` 21 has no `getNotificationAppLaunchDetails` or delivers
  launch details differently from Context.
- A baseline file cannot be kept from growing without moving behaviour you were not asked to move.
- Routing needs a new route on `MaterialApp.routes` or a change to `AuthGate`.
