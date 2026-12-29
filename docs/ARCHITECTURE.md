# Architecture

How NUmer is built: its parts, its layers and the way data moves. What the app does is in
[PRODUCT.md](PRODUCT.md), how to run and deploy it in [INFRASTRUCTURE.md](INFRASTRUCTURE.md) and
the rules for changing it in [AGENTS.md](../AGENTS.md).

## The parts

```mermaid
graph TD
    subgraph App[Flutter app]
        UI[Feature screens] --> State[AppState and feature notifiers]
        State --> Hive[(Hive local database)]
        Sync[SyncService] <--> Hive
        Modules[Module packages]
    end
    subgraph Firebase
        Auth[Auth]
        FS[(Cloud Firestore)]
        Fn[Cloud Functions]
        FCM[Cloud Messaging]
    end
    subgraph Backends[Module backends, one repository each]
        Gradus
        Clavis
        Events[EventsBot]
        Muto
    end
    Sync <--> FS
    UI -->|callables| Fn
    UI -->|sign-in| Auth
    FS -->|triggers| Fn
    Fn --> FS
    Fn --> FCM
    FCM -->|push| App
    Fn -->|signed account events| Backends
    Fn -->|reads the public event list| Events
    Modules -->|HTTPS with a Firebase ID token| Backends
```

| Part | Where | What it does |
|------|-------|--------------|
| App | `lib/` | the Flutter app for iOS, Android and macOS |
| Design system | `packages/numer_ui/` | tokens and components, used by the app and by every module |
| Cloud Functions | `functions/` | accounts, groups, aggregates, nudges, mail and the timetable of classrooms and classes |
| Access rules | `firestore/` | who may read and write each collection |
| Token verifier | `backend/numer_identity/` | the library module backends check NUmer accounts with |
| Modules | their own repositories | GPA, Events, Marketplace and Piano room, added as packages |

| Area | Choice |
|------|--------|
| Framework | Flutter (Dart SDK 3.10 or later) |
| State management | `provider` with `ChangeNotifier` |
| Local persistence | `hive`, `hive_flutter`, `shared_preferences` |
| Calendar | `table_calendar` |
| Notifications | `flutter_local_notifications`, `firebase_messaging`, `timezone` |
| Export | generated `.ics` |
| Firebase SDKs | `firebase_core`, `firebase_auth`, `cloud_firestore`, `cloud_functions`, `firebase_messaging`, `firebase_app_check`, `firebase_crashlytics` |
| Module packages | pinned by git tag in `pubspec.yaml` |

## Inside the app

```text
lib/
  app/        starts everything and joins the features: tabs, routes, module registry
  features/   one folder per domain, each with one public file
  core/       storage, sync, notifications, identity, remote flags
  shared/     widgets that know nothing about the product
```

Imports go one way, `features -> core -> shared`, and a feature uses another only through its
public file. A test enforces it
([the rules](../AGENTS.md#dependency-rules-and-the-boundary-test)).

Study data has its own three folders under `lib/core/data/`:

| Folder | Holds |
|--------|-------|
| `entities/` | the records as Hive stores them |
| `storage/` | reading and writing them on the device |
| `sync/` | sending them to Firestore and bringing changes back |

## How a change travels

1. A feature screen mutates `AppState`.
2. `AppState` writes to Hive through `lib/core/data/storage/storage.dart` (`dirty = true`, a fresh
   `updatedAtMs`).
3. `SyncService` uploads the dirty records to Firestore.
4. A Firestore trigger such as `onStudySessionWrite` recomputes group aggregates.
5. The updated aggregates are read back into the group leaderboards.

**Never write study data to Firestore from UI.** Go through Hive and `SyncService`
([the contract](../AGENTS.md#offline-first-contract)).

## Modules

A module is a package from its own repository, pinned by tag. NUmer shows it when its remote flag
is on, gives it an account token and closes it when the account changes. It does no work before
it is opened. The contract is in [AGENTS.md](../AGENTS.md#modules), the tokens in
[identity](INFRASTRUCTURE.md#identity).

The Telegram row reads only the last answer for this account on this device. Sign-out clears
it. Opening the row or a [link from the bot](INFRASTRUCTURE.md#telegram-links) creates a
short-lived Events client bound to the signed-in uid. Each visit checks again because My events
and the bot can also change the link. An offer names a candidate until the user accepts it.

`LinkReceiver` keeps the latest group invite and Telegram offer in separate in-memory inboxes.
Links wait for sign-in and the shell's opening prompts. Changing accounts drops pending links
from the previous account and closes open sheets.

## Sync in detail

### What is stored where

The app stores study data **in Hive first**. Local entities are marked `dirty` on change and
`SyncService` pushes them to Firestore when online. A local change only pushes.

The daily streak is computed from the union of saved session days and app opening days. The
signed-in shell records the local calendar date in the account's Hive metadata when it comes to
the foreground or the date changes while it is in front. An opening day stays pending until the
sync service acknowledges the write. Pulls add dates to the same set, and concurrent pushes
merge on the server. Openings keep the date seen at the time, so traveling or correcting the
clock never rewrites them. The count walks back from the current date and ignores later dates.
See [Firestore data model](INFRASTRUCTURE.md#data-model).

### When it pulls

Remote changes since the last sync timestamp are pulled on launch, on first bootstrap, on a manual
sync and on resume when the last pull is at least 10 minutes old (or none has happened yet).

### The first sign-in

A reconnect pushes first, then pulls incrementally on the same schedule; only a first bootstrap
pulls in full, and it pulls before it pushes, so the first sign-in of an account waits for the
user document and every collection, never for the device claim. A first connection can outlast the
SDK's 10 s, after which it answers server reads with `unavailable`, so that pull reconnects
Firestore and tries again (after 0.5 s, doubling up to 4 s) for up to 15 s.

After 15 s the user document alone lets it in: the collections follow while that pull still runs,
and if it gives up they come with the next resume, manual sync or reconnect; without the user
document the sign-in fails. Retry on that screen restarts the sync, so it checks the network again
instead of waiting behind the failed run; stopping the old run saves first, which can add up to 5
s.

### Waiting without spinning forever

No signed-in wait in `lib/app/auth_gate.dart` spins forever (`lib/app/loading_guard.dart`): after
3 s it refreshes the ID token, and a saved sign-in the token service refuses (expired, revoked,
deleted or disabled) signs out to the sign-in screen with the reason. A user document listener the
server refuses, or any wait past 45 s (longer than the bootstrap's 15 s), shows an error with
Retry, which checks the token, listens again and restarts an unfinished preparation, and Sign out.

### One push at a time

There is no background timer. A sync requested while another is running runs after it. A record
stays `dirty` until the server acknowledges its write, and a write not acknowledged within 30 s
fails the sync, so a network that reports online without reaching the server never holds the lock.
A record still waiting for that acknowledgement is not sent again until the server answers or the
record changes.

Only `pushInBatches` marks a record clean, once the server has answered, and the record keeps the
time of its local edit: a commit does not return the server's `updatedAt`, so a clean record
always takes the pulled copy and a dirty one keeps its edit until it is pushed (a conflict is
logged when the server copy is newer).

### Records the server refuses

A record the server refuses (`permission-denied` or `invalid-argument`) does not stop the sync:
its batch is sent again one record at a time, and every refused record is parked under the version
that was sent (meta `sync_parked_v2`, reported to Crashlytics by type and id only, and shown in
the Home sync line). It stays dirty on the device, so sign-out keeps the account's data there, and
is skipped until it changes, the app build changes or 24 hours pass; a record parked before is
parked again when it is refused again.

A copy pulled from another device replaces a parked record only when the copy was written after
the latest server time the device had seen when it parked the record, and only while the device
has not edited the record since; an edit made since wins and is retried.

### When the whole account is refused

A refused account is told apart explicitly. The device claim goes through the same rules and App
Check as the records, so a push waits for its answer (30 s per claim sent, so later pushes do not
wait again, and not at sign-out): an accepted claim makes every later refusal in the push the
record's own, and a claim or user document refused with `permission-denied`, or a push while
signed out, stops the push with nothing parked.

A claim that failed, refused or not, is sent again after 1 minute, doubling up to 30 minutes, and
only once the one before it was answered; an answer that arrives after the sync stopped or
restarted changes nothing. Without an answered claim, the first three single writes refused with
nothing accepted also stop the push, and stay dirty and unparked for the next run. A stopped push
is reported once, shows the failed sync line and still pulls, as does a push that failed with
`unavailable`, `deadline-exceeded` or `aborted`, or whose write went unanswered for 30 s.

The push at sign-out skips a refused record, leaves it dirty and goes on. What is guaranteed: a
refused record is never deleted or marked synced on the device, so it stays there through sign-out
and is sent again on each of those retries; it reaches the server only once the server accepts it,
or is replaced by a later copy from another device. One or two refusals before the claim has
answered cannot tell a refused account from refused records, so under an account-wide refusal
while signed in (a rules or App Check problem) they are parked, held for 24 hours and shown on
Home.

### Changes made on two devices

The user document sends only the fields changed since the server last held them (meta
`user_synced_fields_v1`), and a field cleared on the device is deleted on the server. With a
custom avatar image the payload has no `avatarIndex`, so the first dirty push deletes
`avatarIndex` and `profileAvatarIndex` on the server, as intended; older clients that read the
index then see none; a pull into a dirty user document takes the server's other fields and keeps
the local edits for the push.

The profile listener follows the same rule: name, major, contact and goal of a server copy are
taken only where nothing here waits to be sent. A course's `totalMinutes` from another device
replaces the device's own value instead of being reset to 0, but the total is still the last
writer's across devices ([known debt](../AGENTS.md#known-debt)). Habit history is pulled with one
incremental query per habit: its documents carry no owner field, so a collection group query could
not be limited to the account by the rules.

### Devices and timers

`SyncService` also runs a heartbeat to claim and verify active timers across devices, which
records the app's build number as `users/{uid}.appBuild`
(`functions/scripts/send_update_reminder.js` reads it and marks a reminded user with
`updateReminderBuild`). The device claims the account when it first reaches the network in a
session, and only then listens for another device's claim.

### Signing out

Stopping sync, at sign-out or an account switch, saves running timers and waits at most 5 s for
one push; records still unsynced stay on the device for the next sign-in. A sync or pull that
outlives its account writes nothing to the next one.

### Collections and deletions

`SyncService` syncs the user document and the `courses`, `courseGrades`, `semesters`, `sessions`,
`goals`, `habits` (with `history`), `habit_categories` and `classPlans` subcollections. A removed course, grade,
semester, goal, habit or habit category stays remote as `deleted: true`, so other devices see the
removal and do not write the record back. A removed session is pushed as `uid`, `deleted: true`
and `updatedAt` only, a merge that deletes every other session field, because co-members can read
sessions; a pulled tombstone keeps the device's own copy of the fields until the session is
removed locally. A removed habit takes its `history` with it on the server, and its dirty history
entries stay on the device.

### Habits

The habit document also holds its days in the map `l7`. A merge keeps every day it is not told to
remove, so a day taken back is sent as a field delete, and the history entry, which stays as
`deleted: true`, wins over the map on every device. A habit remembers its fields as the server
last held them (`syncedJson`), and a push updates only the fields and days that differ, so a mark
made offline does not touch the name, goal, schedule or category another device changed.

The goal, the schedule and the look are each sent as a whole. When two devices changed the same
one, the write that reaches the server last wins, as for other records; the rules of earlier days
follow the same rule. `deleted` is only ever sent as true, so a deletion wins over any mark or
edit made elsewhere. A habit without that copy, new or changed under a build that did not keep it,
is sent whole, and so is one whose document is gone from the server.

An edited habit carries the rules of its earlier days in `ru`, each with the first day it no
longer holds for; 1.0.3 ignores the field and judges every day by the current goal. A course's
`code` travels on the course document that peers may read.


### First-run tour

The shell owns the tour’s eligibility and records completion per account. Settings ask for it
again through `TourReplay` (`lib/core/navigation/tour_replay.dart`). TourLayer builds
the real screens in a private Navigator under sample providers. The stage mounts the current
tab and uses a pushed route for its current module. Tab changes dispose the previous screen.
TourMark gives the stage access to geometry for a few controls. Sample gestures hit test only
the stage and dispatch a pointer down and up to its results. The guide takes ordinary input
and supplies the accessible description of the step.

Run the standalone entry at [test/tour_preview/main.dart](../test/tour_preview/main.dart)
to exercise the stage without application startup. It accepts LANG (en, ru or kk), DARK and
AUTOPLAY. The app uses the same TourLayer widget.
