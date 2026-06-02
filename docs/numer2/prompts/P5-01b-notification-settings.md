# P5-01b: Notification categories in Settings

**Recommended model:** sonnet   **Effort:** medium
**Risk:** low   **Est.:** 3 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P5-01a

## Goal
One Settings section, "Notifications", with one switch per kind of notification the app
sends: study sessions, nudges from groups and campus reminders. Two of the switches exist
today in a generic list; campus reminders have none.

## Read first
- `AGENTS.md`, `docs/DESIGN.md` sections 4.5, 5.1, 5.2, 5.3, 8 and 12
- `docs/numer2/DECISIONS.md` D-42 (Reminders), D-43 (Notifications)
- `lib/features/account/screens/settings_screen.dart:60-90`
- `lib/features/account/widgets/settings/settings_switches_section.dart` (127 lines)
- `lib/features/account/widgets/settings/settings_about_section.dart` (a section built from
  `NumerSection`, `NumerBlock` and `NumerRow`)
- `lib/features/clavis/clavis_booking_sync.dart`, `lib/features/clavis/` module body (where
  `ClavisBookingSync` is built), `lib/features/events/events_reminders.dart`,
  `lib/features/events/events_module_body.dart`
- `lib/core/upcoming/upcoming_store.dart`, `lib/app/bootstrap.dart:265-285` (providers)
- `lib/features/auth/data/local_user_data.dart:28-48` (`_clearUserPreferences`)
- `functions/src/nudges/send_nudge.ts:69-75` (the server already refuses a nudge when the
  target's `allowNudges` is false)

## Context
- Line numbers are from `main` at `9eded3e` before P5-01a; find P5-01a's files by name.
- The three categories (D-43) and where each switch is stored:

  | Category | What it covers | Switch | Stored |
  |---|---|---|---|
  | Study sessions | the live session notification | the existing `AppState.sessionNotificationsEnabled` / `setSessionNotificationsEnabled` | as today (Hive meta via `Storage`) |
  | Nudges from groups | nudges (push and the Firestore listener) | the existing `AppState.allowNudges` / `setAllowNudges` | as today: the user document's `allowNudges`, synced, read by `sendNudge` |
  | Campus reminders | piano booking and event reminders | new | `SharedPreferences` key `notifications_campus_v1_<uid>`, default on |

  The two existing switches keep their meaning and storage; only their place and labels
  change. Timer-finished, stopwatch and goal notifications report a saved session and stay
  on regardless (D-43).
- With campus reminders off, a booking or a "Remind me" still puts the item in Home's
  Upcoming; only the local notification is not scheduled. Turning the switch off cancels the
  reminder of every stored campus item of that user (`UpcomingStore.cancelReminder` for each
  item whose `moduleId` is `clavis` or `events`). Turning it on schedules nothing by itself;
  reminders set from then on are scheduled.
- Strings:

  | Key | EN | RU | KK |
  |---|---|---|---|
  | `notificationsTitle` | Notifications | Уведомления | Хабарландырулар |
  | `notificationsSessions` | Study sessions | Учебные сессии | Оқу сессиялары |
  | `notificationsSessionsHint` | Session controls while recording | Управление сессией во время записи | Жазу кезінде сессияны басқару |
  | `notificationsGroups` | Nudges from groups | Напоминания от групп | Топтардан еске салулар |
  | `notificationsGroupsHint` | Members can remind you to study | Участники могут напомнить вам об учёбе | Мүшелер сізге оқуды еске сала алады |
  | `notificationsCampus` | Campus reminders | Напоминания кампуса | Кампус еске салулары |
  | `notificationsCampusHint` | Bookings and events you follow | Бронирования и события, за которыми вы следите | Брондаулар мен сіз бақылайтын іс-шаралар |

## Steps
1. `lib/core/notifications/campus_reminder_setting.dart`: `class CampusReminderSetting
   extends ChangeNotifier { CampusReminderSetting(SharedPreferences prefs, {required
   UpcomingStore upcoming}); bool isOn(String uid); Future<void> set(String uid, bool on); }`
   per Context (`set(uid, false)` writes the key, notifies, then cancels the campus reminders
   of that uid). Register it in `bootstrap.dart` as a `ChangeNotifierProvider` after
   `UpcomingStore`.
2. `ClavisBookingSync` and `UpcomingEventsReminders` gain `required bool Function()
   remindersOn`; when it returns false they write the Upcoming item and skip
   `scheduleReminder`. Their module bodies pass `() => setting.isOn(uid)`.
3. `lib/features/account/widgets/settings/settings_notifications_section.dart`:
   `NumerSection(title: l10n.notificationsTitle, child: NumerBlock(children: [three
   NumerRow]))`, each row with title, subtitle (the hints) and a `Switch` as trailing, the
   whole row toggling. Remove the nudge and session cards from
   `settings_switches_section.dart` (lines 28-50). In `settings_screen.dart` place the new
   section directly before `SettingsSwitchesSection`.
4. In `_clearUserPreferences` add `await prefs.remove('notifications_campus_v1_$uid');`
   next to the `muto_rules_accepted_v1_` line.
5. Strings: add the keys; `flutter gen-l10n`. Remove `wantToReceiveNudges`,
   `wantToReceiveNudgesDescription`, `sessionNotification` and
   `sessionNotificationDescription` from the three ARB files only if nothing else uses them
   (`grep -rn` first).
6. Tests:
   - `test/core/notifications/campus_reminder_setting_test.dart`: default on; off persists per
     uid and does not affect another uid; turning off cancels the reminders of the user's
     `clavis` and `events` items and not of other items (fake `cancelNotification` counting ids).
   - `test/features/clavis/clavis_booking_sync_test.dart` and
     `test/features/events/events_reminders_test.dart`: with `remindersOn` false the item is
     written and nothing is scheduled.
   - `test/features/account/settings_notifications_section_test.dart`: three rows render in EN
     and RU; tapping the nudge row calls `setAllowNudges(false)` (fake `AppState` subclass or
     the existing test harness of the settings tests); tapping the campus row flips the setting.
7. Run `./scripts/verify.sh`.
8. Screenshots of Settings scrolled to the new section: light and dark, EN and RU, KK (the
   labels are long), one at text scale 1.3.

## Non-goals
- No server-side category field: nudges already have `allowNudges`, and no other push exists.
- No change to what the session switch controls.
- No switches for habits or announcements (they send nothing, D-43).

## Constraints
- Offline-first contract: UI never writes Firestore. `setAllowNudges` already goes through `Storage` and `SyncService`.
- Every user-facing string goes in `lib/l10n/app_en.arb`, `app_ru.arb` and `app_kk.arb`, following the copy rules in `docs/DESIGN.md` section 8. Run `flutter gen-l10n`; never hand-edit `lib/l10n/app_localizations*.dart`.
- Import a feature only through its barrel. Direction is `features -> core -> shared`.
- `AppState` is frozen (`AGENTS.md` "Known debt"): no new field or method in it.
- Tests use `flutter_test` and hand-written fakes. No mocking package.
- UI: only the tokens and components of `docs/DESIGN.md`. No new colour, radius, text style, icon package or font.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings, no debug prints, no commented-out code, no emoji.
- Size (`AGENTS.md` "Size", D-33): every file you create or edit under `lib/` stays under 400 lines, every function under about 60. A file listed in `scripts/file_size_baseline.txt` may only shrink. Never add a new path to the baseline.
- Do not deploy, do not push, do not connect to any server or production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit (`docs/PRODUCT.md` Settings).

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] The tests of step 6 exist and pass.
- [ ] Screenshots of step 8 are attached, and the report answers each review item of `DESIGN.md` section 11 with yes or no.
- [ ] No new comment breaks the comment rule; no debug prints or commented-out code (check the diff).

## User actions
- None.

## Deliverable
Branch `numer2/p5-01b-notification-settings`, one commit, message `feat: add notification categories to settings` (subject line only). Do not push.
Report: files changed, test output, screenshots, the section 11 answers.

## Stop and ask if
- `NumerRow` cannot take a `Switch` as trailing with a subtitle.
- The Clavis or Events module body builds its sync object somewhere that cannot read a provider.
