# Infrastructure

How NUmer is set up, built, run, deployed and operated. For *what it does* see
[PRODUCT.md](PRODUCT.md); for contributor rules and the repository layout see
[AGENTS.md](../AGENTS.md). This file is the single source of truth for the runtime system, the
backend and the commands.

An **owner command** is run only by the owner: it deploys, signs a release, needs production
credentials or runs on the module host. No one working on a task connects to a server.

## Overview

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

### Architecture — offline-first client/server

The app stores study data **in Hive first**. Local entities are marked `dirty` on change and
`SyncService` pushes them to Firestore when online. A local change only pushes. Remote changes
since the last sync timestamp are pulled on launch, on first bootstrap, on a manual sync and on
resume when the last pull is at least 10 minutes old (or none has happened yet). A reconnect
pushes first, then pulls incrementally on the same schedule; only a first bootstrap pulls in full,
and it pulls before it pushes, so the first sign-in of an account waits for the user document
and every collection, never for the device claim. A first connection can outlast the SDK's 10 s,
after which it answers server reads with `unavailable`, so that pull reconnects Firestore and
tries again (after 0.5 s, doubling up to 4 s) for up to 15 s. After 15 s the user document
alone lets it in: the collections follow while that pull still runs, and if it gives up they
come with the next resume, manual sync or reconnect; without the user document the sign-in fails. Retry on that screen
restarts the sync, so it checks the network again instead of waiting behind the failed run;
stopping the old run saves first, which can add up to 5 s.
No signed-in wait in `lib/app/auth_gate.dart` spins forever (`lib/app/loading_guard.dart`): after
3 s it refreshes the ID token, and a saved sign-in the token service refuses (expired, revoked,
deleted or disabled) signs out to the sign-in screen with the reason. A user document listener
the server refuses, or any wait past 45 s (longer than the bootstrap's 15 s), shows an error with
Retry, which checks the token, listens again and restarts an unfinished preparation, and Sign out.
There is no background timer. A sync requested while another is running runs after it. A record
stays `dirty` until the server acknowledges its write, and a write not acknowledged within 30 s
fails the sync, so a network that reports online without reaching the server never holds the
lock. A record still waiting for that acknowledgement is not sent again until the server answers
or the record changes. Only `pushInBatches` marks a record clean, once the server has answered,
and the record keeps the time of its local edit: a commit does not return the server's
`updatedAt`, so a clean record always takes the pulled copy and a dirty one keeps its edit
until it is pushed (a conflict is logged when the server copy is newer). A record the server refuses (`permission-denied` or `invalid-argument`)
does not stop the sync: its batch is sent again one record at a time, and every refused record
is parked under the version that was sent (meta `sync_parked_v2`, reported to Crashlytics by
type and id only, and shown in the Home sync line). It stays dirty on the device, so sign-out
keeps the account's data there, and is skipped until it changes, the app build changes or 24
hours pass; a record parked before is parked again when it is refused again. A copy pulled
from another device replaces a parked record only when the copy was written after the latest
server time the device had seen when it parked the record, and only while the device has not
edited the record since; an edit made since wins and is retried. A refused account is told
apart explicitly. The device claim goes through the same rules and App Check as the records,
so a push waits for its answer (30 s per claim sent, so later pushes do not wait again, and
not at sign-out): an accepted claim makes every later refusal in the push the record's own,
and a claim or user document refused with `permission-denied`, or a push while signed out,
stops the push with nothing parked. A claim that failed, refused or not, is sent again after
1 minute, doubling up to 30 minutes, and only once the one before it was answered; an answer
that arrives after the sync stopped or restarted changes nothing. Without an answered claim, the
first three single writes refused with nothing accepted also stop the push, and stay dirty and
unparked for the next run. A stopped push is reported once, shows the failed sync line and
still pulls, as does a push that failed with `unavailable`, `deadline-exceeded` or `aborted`,
or whose write went unanswered for 30 s. The push at
sign-out skips a refused record, leaves it dirty and goes on. What is guaranteed: a refused
record is never deleted or marked synced on the device, so it stays there through sign-out
and is sent again on each of those retries; it reaches the server only once the server accepts
it, or is replaced by a later copy from another device. One or two refusals before the claim
has answered cannot tell a refused account from refused records, so under an account-wide
refusal while signed in (a rules or App Check problem) they are parked, held for 24 hours and
shown on Home. The user document sends only the fields changed
since the server last held them (meta `user_synced_fields_v1`), and a field cleared on the
device is deleted on the server. With a custom avatar image the payload has no `avatarIndex`, so
the first dirty push deletes `avatarIndex` and `profileAvatarIndex` on the server, as intended;
older clients that read the index then see none; a pull into a dirty user document takes the server's other
fields and keeps the local edits for the push. The profile listener follows the same rule:
name, major, contact and goal of a server copy are taken only where nothing here waits to be sent. A course's `totalMinutes` from another device
replaces the device's own value instead of being reset to 0, but the total is still the last
writer's across devices ([known debt](../AGENTS.md#known-debt)). Habit history is pulled with one incremental
query per habit: its documents carry no owner field, so a collection group query could not be
limited to the account by the rules. It also runs a heartbeat to claim and verify active timers across devices,
which records the app's build number as `users/{uid}.appBuild`
(`functions/scripts/send_update_reminder.js` reads it and marks a reminded user with
`updateReminderBuild`). The device claims the account
when it first reaches the network in a session, and only then listens for another device's claim.
Stopping sync, at sign-out or an account switch, saves running timers and waits at most 5 s for
one push; records still unsynced stay on the device for the next sign-in. A sync or pull that
outlives its account writes nothing to the next one. It syncs the user document and the `courses`,
`courseGrades`, `semesters`, `sessions`, `goals`, `habits` (with `history`) and `habit_categories` subcollections.
A removed course, grade, semester, goal, habit or habit category stays remote as `deleted: true`, so other
devices see the removal and do not write the record back. A removed session is pushed as
`uid`, `deleted: true` and `updatedAt` only, a merge that deletes every other session field,
because co-members can read sessions; a pulled tombstone keeps the device's own copy of the
fields until the session is removed locally. A removed habit takes its `history` with it on the
server, and its dirty history entries stay on the device. The habit document also holds its
days in the map `l7`. A merge keeps every day it is not told to remove, so a day taken back is
sent as a field delete, and the history entry, which stays as `deleted: true`, wins over the map
on every device. A habit remembers its fields as the server last held them (`syncedJson`), and a
push updates only the fields and days that differ, so a mark made offline does not touch the name,
goal, schedule or category another device changed. The goal, the schedule and the look are each
sent as a whole. When two devices changed the same one, the write that reaches the server last
wins, as for other records; the rules of earlier days follow the same rule. `deleted` is only ever
sent as true, so a deletion wins over any mark or edit made elsewhere. A habit without that copy,
new or changed under a build that did not keep it, is sent whole, and so is one whose document is
gone from the server. An edited habit carries the
rules of its earlier days in `ru`, each with the first day it no longer holds for; 1.0.3 ignores
the field and judges every day by the current goal. A course's `code` travels on the
course document that peers may read.

Data flow, end to end:

1. A feature screen mutates `AppState`.
2. `AppState` writes to Hive through `lib/core/data/storage.dart` (`dirty = true`, a fresh
   `updatedAtMs`).
3. `SyncService` uploads the dirty records to Firestore.
4. A Firestore trigger such as `onStudySessionWrite` recomputes group aggregates.
5. The updated aggregates are read back into the group leaderboards.

**Never write study data to Firestore from UI.** Go through Hive and `SyncService`
([the contract](../AGENTS.md#offline-first-contract)).

| Area | Choice |
|------|--------|
| Framework | Flutter (Dart SDK 3.10 or later) |
| State management | `provider` with `ChangeNotifier` |
| Local persistence | `hive`, `hive_flutter`, `shared_preferences` |
| Calendar | `table_calendar` |
| Notifications | `flutter_local_notifications`, `firebase_messaging`, `timezone` |
| Export | `excel` (`.xlsx`), plus generated `.csv` and `.ics` |
| Firebase SDKs | `firebase_core`, `firebase_auth`, `cloud_firestore`, `cloud_functions`, `firebase_messaging`, `firebase_app_check`, `firebase_crashlytics` |
| Module packages | pinned by git tag in `pubspec.yaml` |

## Setup

| Tool | Version | Needed for |
|------|---------|------------|
| Flutter | 3.38.5, as CI uses | the app and `packages/numer_ui` |
| Node.js | 22 | Cloud Functions and the owner scripts in `functions/` |
| Java | 17 | Android builds |
| Java | 21 | the Firebase emulators and emulator tests |
| Firebase CLI | `firebase-tools`, pinned in `functions/package.json` for npm scripts | emulators and deploys |
| Xcode and CocoaPods | current stable | iOS and macOS builds |
| `uv`, Python 3.12 | current | the identity library |
| `shellcheck` | current | `verify.sh` skips the `infra/` lint without it |
| Docker | current | the `infra/` self-tests |

Install the dependencies:

```bash
flutter pub get
```

```bash
(cd functions && npm ci)
```

A clone has no Firebase config files, which are git-ignored. The build reads
`google-services.json` in `android/app/` and `GoogleService-Info.plist` in `ios/Runner/`; see
[Environments](#environments) for where each environment's files come from.

## Environments

`APP_ENV` (`production` by default, or `staging`) picks the Dart Firebase options. On Android the
native config file also initialises the default app, so it must be switched together with
`APP_ENV`: a mismatch fails Firebase initialisation. The production project is `numer-60744`;
the aliases `default` and `staging` are in `.firebaserc`.

| Environment | Dart settings | Config files (git-ignored) |
|-------------|---------------|----------------------------|
| Emulator | the staging defines plus `USE_FIRESTORE_EMULATOR=true` | `functions/.secret.local`, `functions/.env.local` and the staging files |
| Staging | `env/staging.json` | `env/staging.json`, `functions/.env.<staging id>`, `*.staging.*` native files |
| Production | `FIREBASE_ANDROID_API_KEY` and `FIREBASE_IOS_API_KEY` defines | `functions/.env.numer-60744`, `*.production.*` native files |

- The saved native files live beside the ones the build reads, named with `.staging` or
  `.production` before the extension. Switching copies both over the active files:

  ```bash
  ./scripts/use_firebase_env.sh staging
  ```

  ```bash
  ./scripts/use_firebase_env.sh production
  ```

  An active production file with no saved copy is saved first. The script refuses to switch when
  the active and saved production files differ, or when a file for the target is missing.
- Create `env/staging.json` from `env/staging.example.json`. The values come from
  `firebase apps:sdkconfig` for the staging apps; the storage bucket and the API keys must equal
  those in the native files. A staging build refuses the production project id.
- Before the first staging deploy, set the `MAIL_API_KEY` and `AUTH_CODE_SECRET` secrets in that
  project.
- Staging normally runs in debug. A staging release build needs App Check registered for the
  staging apps.

| Define | Meaning |
|--------|---------|
| `APP_ENV` | `production` or `staging`; any other value fails at start |
| `FIREBASE_ANDROID_API_KEY`, `FIREBASE_IOS_API_KEY` | production API keys; macOS uses the iOS options |
| `STAGING_FIREBASE_*` | the staging options, listed in `env/staging.example.json` |
| `USE_FIRESTORE_EMULATOR` | points the app at the local emulators |
| `ENABLE_APPCHECK` | activates App Check with the debug provider outside release builds |

`lib/core/firebase_options.dart` was first generated by FlutterFire (the `flutter` block in
`firebase.json`) and is now edited by hand: regenerating it would drop the staging options.

### Emulators

Copy the example secrets once:

```bash
cp functions/.secret.local.example functions/.secret.local
```

Then start the Auth, Firestore and Functions emulators:

```bash
./scripts/start_emulators.sh
```

- Without `functions/.secret.local` the Functions emulator reads the declared secrets from the
  project's Secret Manager, so a bare `firebase emulators:start`, which runs as the production
  project, would load production secrets and send real mail. Always use the script (`npm start`
  in `functions/` runs it): it runs under the staging project id and refuses to start until every
  secret in the example file is set. `DRY_RUN=1` prints the emulator command instead.
- For the email code flows, put `MAIL_PROVIDER=console` and `AUTH_ENFORCE_APPCHECK=off` in the
  git-ignored `functions/.env.local`. No mail is sent; the log shows only the subject, so the code
  itself cannot be read there.
- `USE_FIRESTORE_EMULATOR=true` points Auth (9099), Firestore (8080) and Functions (5001) at
  `localhost` and skips App Check. Other Firebase services, such as Cloud Messaging, still reach
  the project in the app's options.
- Run the app with the staging defines: with production options its project id differs from the
  emulators' and its function calls do not reach them.
- A release build with `APP_ENV=production` refuses to start with the switch on.
- On Android the Firebase plugins replace `localhost` with the Android emulator's alias for the
  host, which works from an Android emulator only. Because of that, `adb reverse tcp:8080 tcp:8080` (and the same
  for 5001 and 9099) does not connect a physical Android device.

## Verify and CI

```bash
./scripts/verify.sh
```

It gets dependencies, regenerates localizations, checks formatting, analysis, ARB parity, copy,
design, file size and doc paths, runs the Flutter tests with the coverage floor, repeats the
local day tests under fixed time zones (`scripts/check_time_zones.sh`), builds and unit
tests the functions, lints the `infra/` scripts and verifies `packages/numer_ui`. What it does
not run:

| Command | Run it when you change |
|---------|------------------------|
| `(cd functions && npm run test:emulator)` | functions or Firestore rules (needs Java 21) |
| `./backend/numer_identity/scripts/verify.sh` | the identity library (needs `uv`) |
| `bash infra/host/test/run.sh` | the host scripts (needs Docker) |
| `bash infra/backup/test/run.sh` | the restore test (needs Docker) |
| `bash infra/monitor/test/run.sh` | the monitor |
| `bash infra/deletion-drill/test/run.sh` | the module deletion check (needs Docker) |
| `./scripts/check_size_budget.sh` | dependencies, assets or a module (needs release signing) |

Do not run `verify.sh` and `test:emulator` at the same time in one checkout: `verify.sh` runs
`npm ci`, which replaces the functions dependencies under the running emulator suite. Each emulator
suite starts by clearing the Firestore and Auth emulators, and the suites run one at a time.

The functions unit tests alone:

```bash
(cd functions && npm test)
```

### CI

- `.github/workflows/ci.yml` runs on pull requests and pushes to `main`, in four jobs:
  `flutter` (`verify.sh` and the `numer_ui` checks), `functions-emulator`, `infra` (shellcheck
  with the host, backup, monitor and deletion drill tests) and `size`.
- `size` builds an arm64 release APK, debug-signed with a placeholder Firebase config, and
  enforces the [download size budget](PERFORMANCE.md#budgets). It fails until a
  [baseline](PERFORMANCE.md#baseline) is committed.
- `.github/workflows/identity.yml` runs the identity library's script (ruff, mypy strict, pytest
  with a 95% coverage floor) on Python 3.12 when a pull request or a push to `main` touches
  `backend/numer_identity/`.

## Run

Switch the native files first ([Environments](#environments)), and have a simulator, emulator or
device running.

Against the emulators:

```bash
flutter run --dart-define-from-file=env/staging.json --dart-define=USE_FIRESTORE_EMULATOR=true
```

Against staging:

```bash
flutter run --dart-define-from-file=env/staging.json
```

Against production:

```bash
flutter run --dart-define=FIREBASE_ANDROID_API_KEY=<key> --dart-define=FIREBASE_IOS_API_KEY=<key>
```

Cold start is measured on a device in profile mode ([budgets](PERFORMANCE.md#budgets)); the
script passes no defines:

```bash
./scripts/measure_startup.sh <device id>
```

## Release

The commands in this section are owner commands. The order of the next release is in the
[release plan](numer2/RELEASE.md).

- The version and build number are `version` in `pubspec.yaml`.
- Android release signing reads `key.properties` in `android/` (`keyAlias`, `keyPassword`,
  `storeFile`, `storePassword`), which is git-ignored. The `numerDebugSigning` Gradle property
  is for the CI size job only.
- Switch to the production native files, then build with the production keys. A production
  release build without the key of its platform refuses to start, which includes
  `flutter run --release`:

  ```bash
  flutter build appbundle --dart-define=FIREBASE_ANDROID_API_KEY=<key>
  ```

  ```bash
  flutter build ios --dart-define=FIREBASE_IOS_API_KEY=<key>
  ```

  ```bash
  flutter build macos --dart-define=FIREBASE_IOS_API_KEY=<key>
  ```

- The Live Activity extension takes its version and build number from the same `version`.
- The app's privacy manifest is `ios/Runner/PrivacyInfo.xcprivacy`; a new kind of collected
  data or required-reason API is declared there.
- `./scripts/check_size_budget.sh` compares the download size with
  `scripts/size_baseline.txt`; `--record` writes a new baseline.
- Modules depend on `packages/numer_ui` by the tag `numer-ui-v<version>` and on the identity
  library by `identity-v<version>`. A tag equals the package version and is never moved.
- A module release is a tag in its own repository, then a new pin in `pubspec.yaml`.
- Icons are generated by `flutter_launcher_icons` from `assets/icon/app_icon.png`.
- Before widening access to Marketplace, complete [App review](APP_REVIEW.md).

## Deploy order

Every deploy is an owner command. Deploy to staging first:

```bash
./scripts/deploy_staging.sh
```

It builds the functions and deploys functions, rules and indexes to the `staging` alias only. It
refuses a missing alias, the production id and a missing `functions/.env.<staging id>`;
`DRY_RUN=1` prints the command without building. It sets no secrets and no TTL policies.

The table is the order for a fresh project. For the current production rollout, the
[release plan](numer2/RELEASE.md) is authoritative for the order, and
[USER_ACTIONS.md](numer2/USER_ACTIONS.md) has the steps and checks.

| Order | What | Why in this place | Rollback and care |
|-------|------|-------------------|-------------------|
| 1 | secrets and TTL policies | a deploy fails on a declared secret that does not exist | |
| 2 | functions that fill `groupIndex` and `publicProfiles`, then their backfills (B-3) | the rules read these collections | both functions retry failed events: answer yes when the CLI asks to confirm that |
| 3 | Firestore rules, then watch denied requests for 24 hours (B-4) | they must find the collections full | Rollback: save the current rules from the console before deploying, then paste them back there and publish |
| 4 | indexes | `sweepDeletedUsers` and `retryAccountEvents` query them | |
| 5 | the remaining functions, with aggregates in shadow mode first (B-6) | see [Aggregates](#aggregates) | Rollback: set `AGG_INCREMENTAL=off` and redeploy |
| 6 | hosting (the invite page), `config/app` with every module off, then the app release | iOS and Android check the link files when the app is installed; modules stay hidden | `scripts/check_hosting.sh` stops the deploy until the Play signing fingerprint is set |
| 7 | per module: back up, set its secrets, redeploy the backend | it must accept events before they are routed | |
| 8 | add the module to `ACCOUNT_EVENT_TARGETS`, deploy functions | see [Account events](#account-events) | |
| 9 | set its `baseUrl`, then open its flag in steps | see [Flags and base URLs](#flags-and-base-urls) | |
| 10 | after most users update: the stricter rules still waiting | older app versions need the wider ones | |

```bash
firebase deploy --only functions:onGroupMemberWrite,functions:onUserProfileWrite --project numer-60744
```

```bash
firebase deploy --only firestore:rules --project numer-60744
```

```bash
firebase deploy --only firestore:indexes --project numer-60744
```

```bash
firebase deploy --only functions --project numer-60744
```

A functions deploy builds first (`predeploy` in `firebase.json`). Name the project on every
command: `default` in `.firebaserc` is production, so `npm run deploy` in `functions/` takes
`-- --project <project id>`.

The backfills run from `functions/` after `npm run build`, with
`GOOGLE_APPLICATION_CREDENTIALS` set. Run each with `--dry-run` first; all are safe to repeat.

```bash
GCLOUD_PROJECT=numer-60744 FORCE_BACKFILL=1 node scripts/backfill_group_index.js --dry-run
```

```bash
GCLOUD_PROJECT=numer-60744 FORCE_BACKFILL=1 node scripts/backfill_public_profiles.js --dry-run
```

After `onGroupWrite` and the indexes are deployed ([group search](#group-search)):

```bash
GCLOUD_PROJECT=numer-60744 FORCE_BACKFILL=1 node scripts/backfill_group_search.js --dry-run
```

TTL policies are set in the Firestore console, not by a deploy: `nudges.expiresAt`, `nudgeLimits.expiresAt`,
`joinAttempts.expiresAt`, `groupInvites.expiresAt`, `authCodes.ttlAt` (not `expiresAt`: a code's reset ticket outlives its
code), `authRateLimits.expiresAt`, `mailQueue.expiresAt`, `authAudit.expiresAt`,
`deletedUsers.expiresAt`, `accountEvents.expiresAt` and `roleAudit.expiresAt`
([audit retention](#audit-retention)).

## Firebase

- **Auth**: email and password, with the address verified by an emailed 6-digit code.
- **Firestore**: the cloud store. Rules are in `firestore/firestore.rules`, indexes in
  `firestore/firestore.indexes.json`, both wired in `firebase.json`.
- **Cloud Functions**: Node.js 22 and TypeScript in `functions/`.
- **Cloud Messaging**: nudge push notifications.
- **Crashlytics**: crash reports from release builds only, tagged with the uid and nothing else
  about the user, sent through `lib/core/observability/`. Collection is off in
  `AndroidManifest.xml` and `Info.plist`, and the app turns it on at runtime.
- **App Check**: activated by the app in release builds (Play Integrity and App Attest), and in
  other builds only with `ENABLE_APPCHECK=true`. The email code callables enforce it by default,
  the other callables only when listed (see [switches](#switches-and-secrets)).

### Data model

[The rules](../firestore/firestore.rules) are the source of truth for access. **Co-members** are
signed-in users who share a group with the owner according to `groupIndex`, never according to
`users.groupIds`. "Server" means only Cloud Functions and the Admin SDK write.

| Path | Access | Contents |
|------|--------|----------|
| `groups/{groupId}` | signed in reads a public group, otherwise members and admins; the creator creates and deletes; admins edit unless `adminsEdit` is false; only the creator changes `adminsEdit`, `membersInvite` and `nudges`; the count moves by one; `name` 1 to 60 characters, `description` at most 500, `visibility` `public` or `private`; the server replaces blocked words ([group text filter](#group-text-filter)) and alone writes `searchTerms` ([group search](#group-search)) | group metadata |
| `groups/{groupId}/members` | members and admins read, any signed-in user for a public group; users add themselves (installed versions only, see below); the creator changes roles; admins remove members, only the creator removes an admin, and nobody removes the creator, who leaves through `leaveGroup` | membership and role |
| `groups/{groupId}/invites` | no client reads or writes; admins may still delete through the group-wide delete | invites, unused |
| `groups/{groupId}/secrets` | admins; a new `joinCode` is 8 to 64 letters and digits, an older shorter one may be saved unchanged | join code of versions before 2.0.0 |
| `groups/{groupId}/aggregates` | members read, any signed-in user for a public group; server writes; admins and the member delete | member statistics |
| `users/{userId}` | any signed-in user gets, nobody lists, owner writes | account and profile; `setupPending: true` marks an account made with 2.0.0 or later until `profileComplete` is true, `isNewUser` says nothing because 1.0.3 sets it for every account |
| `users/{userId}/aggregates` | owner and co-members read; server writes; owner deletes | `statistics` and `courseBreakdown` |
| `users/{userId}/sessions` | owner writes, `seconds` at most 86400, a new or changed `startUtc` a timestamp from 2024-01-01 UTC to an hour ahead (the app offers days from 2025-01-01 local, and migrated daily totals use their own day); a tombstone (`deleted: true`) changes only session fields and never keeps its start for a session that comes back; co-members read | study sessions |
| `users/{userId}/courses` | owner writes; co-members read | courses |
| `users/{userId}/aggState` | server only | aggregate ledger |
| `users/{userId}/courseGrades` | owner | grade records |
| `users/{userId}/semesters` | owner | semesters |
| `users/{userId}/studySessions` | owner | study sessions of an older layout |
| `users/{userId}/studyTimes` | owner | study times |
| `users/{userId}/courseGoals` | owner | course goals |
| `users/{userId}/courseProgress` | owner | course progress |
| `users/{userId}/goals` | owner | goals |
| `users/{userId}/reflections` | owner | session reflections |
| `users/{userId}/preferences` | owner | preferences |
| `users/{userId}/aiLogs` | owner | course analysis logs |
| `users/{userId}/stats` | owner | statistics |
| `users/{userId}/meta` | owner | metadata |
| `users/{userId}/fcmTokens` | owner | push tokens; the document id and its `token` field are the token, which stays only under the user who wrote it last, and sign-out deletes it |
| `users/{userId}/groupMemberships` | owner reads and creates; owner updates, the group creator only `role` of a member; the owner deletes, and whoever may remove the member from the group | the user's groups |
| `users/{userId}/nudgeCooldowns` | owner | nudge cooldowns |
| `users/{userId}/habits` | owner | habits; `dk` holds the start and end as days, each with the moment in `sd` or `ed` it belongs to, and counts only while that moment is unchanged |
| `users/{userId}/habits/{habitId}/history` | owner | habit history |
| `users/{userId}/habit_categories` | owner | habit categories |
| `users/{userId}/connections` | owner | connections |
| `users/{userId}/connectionGroups` | owner | connection groups |
| `email_index` | no reads; a user writes only the entry for their own address | email to uid, written by older app versions; `functions/scripts/delete_email_index.js` empties it ([C-7](numer2/USER_ACTIONS.md#c-7-adoption-check-reminder-then-rules-stage-2-p1-08)) |
| `nudges` | the receiver reads and sets status `delivered`; server creates | nudges; `pending` when no phone took the push, then the app shows it at its next start; `expiresAt` 7 days after the nudge |
| `publicProfiles` | owner and co-members get; server writes | profile fields peers may read |
| `groupIndex` | owner gets; server writes | groups a user belongs to |
| `config` | signed in gets; server writes | `config/app` flags |
| `feed` | signed in gets; server writes | `feed/current` |
| `roomSchedule` | signed in gets; server writes | `roomSchedule/current`, the [classroom timetable](#classrooms) |
| `mailQueue` | server only | queued mail |
| `nudgeLimits` | server only | nudge rate limits |
| `joinAttempts` | server only | join code attempts, links that did not open and joins per day |
| `groupInvites` | server only | [invite links](#group-invite-links): the document id is the token of the link, with `groupId`, `lifetimeDays`, `wasPublic` and `expiresAt` |
| `authCodes` | server only | email codes, as HMACs |
| `authRateLimits` | server only | email code counters |
| `authAudit` | server only | email code audit, hashes only |
| `deletedUsers` | server only | deletion markers |
| `accountEvents` | server only | events for module backends; `expiresAt` 90 days after delivery |
| `announcements` | server only | news source |
| `feedState` | server only | first-seen times of feed events |
| `roleAudit` | server only | role changes; `expiresAt` one year after the entry |

Three rules stay looser for installed versions, which cannot be changed:

- A user may still create their own member document in a public group directly, without the
  daily limit, because 1.0.3 joins that way. 2.0.0 joins through `joinPublicGroup`, so the
  limit of 10 joins a day binds only 2.0.0 and later clients, and anyone who writes to
  Firestore directly is not limited, until the stage 2 rules close the direct branch.
- Any signed-in user may list groups by name, private ones included, because the search of 1.0.3
  does not filter by visibility. The search of 2.0.0 asks for public groups only, so stage 2 can
  limit the list to them.
- A tombstone may keep every session field, `notes` included, because installed versions push
  the whole session with `deleted: true`. 2.0.0 writes only `uid`, `deleted` and `updatedAt`
  and removes the rest (H-04), and `functions/scripts/strip_deleted_sessions.js` strips the
  tombstones already stored ([RELEASE.md §3 step 5a](numer2/RELEASE.md#step-5a-strip-deleted-sessions-h-04)).
  Once the older versions are gone, `validSessionTombstone` checks that the resulting document
  has no session field but those three; the changed keys include the removed ones, so the
  check is on the written document, not on `affectedKeys`.

### Group invite links

A link is `https://numer.web.app/g/<token>`, with a random token of 8 letters and digits. A group
has one working link at a time, kept in `groupInvites`, which only the server reads.

| | Private group | Public group |
|---|---|---|
| Who gets the link | admins, and members while the group has `membersInvite` | any member |
| Works for | 1, 7 or 30 days, or until replaced; 7 at first | always |
| Ends | when its time is over, when an admin replaces it, when a member is removed (2.0.0 replaces it first, older versions do not) | when the group is deleted or becomes private |

- When a private group becomes public, `onGroupWrite` turns its link into a public one and deletes
  its old join code, so neither opens the group once it is private again.
- Replacing a link also deletes the old join code of the group.
- An unknown, ended and replaced link give one answer, so a guess learns nothing. An account may
  try 30 wrong links and join 10 groups in a UTC day.
- `previewGroupInvite` returns the name, description, member count and visibility, never who is
  in the group.
- The phone opens the app on the link through `apple-app-site-association` and `assetlinks.json`
  in `hosting/public/.well-known/`. Where it does not, the page offers `numer://g/<token>` and the
  store. The page names no group and loads nothing from other hosts.

### Cloud Functions (`functions/src/`)

`functions/src/index.ts` only re-exports, one folder per area, and
`functions/test/unit/exports.test.ts` pins the exported names. "App Check list" means the
callable enforces App Check when `APPCHECK_ENFORCED` names it. Callables require a signed-in
user, except the three password reset ones.

| Name | Trigger | Area | Purpose | Secrets and switches |
|------|---------|------|---------|----------------------|
| `onStudySessionWrite` | write of a session | `aggregates` | recompute user and group aggregates | `AGG_INCREMENTAL`, `AGG_SHADOW_PERCENT` |
| `onCourseWrite` | write of a course | `aggregates` | recompute when visibility, name, colour or deletion changes | `AGG_INCREMENTAL`, `AGG_SHADOW_PERCENT` |
| `onGroupMemberDelete` | delete of a member | `groups` | clean up membership associations | none |
| `onGroupMemberWrite` | create or delete of a member, retried | `groups` | maintain `groupIndex` | none |
| `onGroupWrite` | write of a group, retried | `groups` | replace a name or description that has a blocked word ([group text filter](#group-text-filter)); close the private links of a group that becomes public; keep `searchTerms` in step with the name ([group search](#group-search)) | `GROUP_BLOCKED_WORDS` |
| `deleteGroupCallable` | callable | `groups` | delete a group with its members and aggregates | App Check list |
| `leaveGroup` | callable | `groups` | remove the caller; an owner's group goes to a random admin, else a random member, whose account is not being deleted, and is deleted when there is none | App Check list |
| `makeGroupOwner` | callable | `groups` | the owner gives the group to another member whose account is not being deleted, and stays an admin | App Check list |
| `joinPrivateGroup` | callable | `groups` | join by code, for versions before 2.0.0 | App Check list |
| `getGroupInvite`, `updateGroupInvite` | callable | `groups` | the [invite link](#group-invite-links) of a group, its lifetime and its replacement | App Check list |
| `previewGroupInvite`, `joinByInvite` | callable | `groups` | what a link leads to, and joining by it | App Check list |
| `joinPublicGroup` | callable | `groups` | add the member to a public group, at most 10 joins per account per UTC day | App Check list |
| `onUserProfileWrite` | write of a user, retried | `profiles` | mirror public fields into `publicProfiles` | none |
| `sendNudge` | callable | `nudges` | refuse when the group has `nudges` off, send a push in the `language` of the receiver's user document to every device token, 500 per request, and store the nudge as `delivered` or `pending`; push and copy share `notificationId` | App Check list |
| `onPushTokenWrite` | write of a push token, retried | `nudges` | remove the same token from other users, at most 20 documents looked at per event (collection group index on `fcmTokens.token`) | none |
| `setUserRoles` | callable | `roles` | an administrator sets module roles ([Roles](#roles)) | App Check list |
| `deleteAccountCallable` | callable | `account` | disable the auth user and mark it for the purge | App Check list, `DELETE_REQUIRES_RECENT_AUTH` |
| `onUserDeletionRequested` | write of a deletion marker, retried | `account` | purge the user | none |
| `sweepDeletedUsers` | daily | `account` | remove what a signed-in device wrote after a purge | none |
| `onAccountEventCreated` | create of an account event | `account` | deliver it to the module backends | `ACCOUNT_EVENT_TARGETS`, `ACCOUNT_EVENTS_SECRET_<MODULE>` |
| `retryAccountEvents` | every 15 minutes | `account` | retry deliveries that are due | `ACCOUNT_EVENT_TARGETS`, `ACCOUNT_EVENTS_SECRET_<MODULE>` |
| `sendEmailVerificationCode` | callable | `auth` | email a 6-digit verification code | `AUTH_CODE_SECRET`, `MAIL_API_KEY`, `AUTH_ENFORCE_APPCHECK` |
| `verifyEmailCode` | callable | `auth` | mark the email verified | `AUTH_CODE_SECRET`, `MAIL_API_KEY`, `AUTH_ENFORCE_APPCHECK` |
| `requestPasswordResetCode` | callable | `auth` | queue a reset code | `AUTH_CODE_SECRET`, `AUTH_ENFORCE_APPCHECK` |
| `verifyPasswordResetCode` | callable | `auth` | trade the code for a single-use ticket | `AUTH_CODE_SECRET`, `AUTH_ENFORCE_APPCHECK` |
| `confirmPasswordReset` | callable | `auth` | set the new password | `AUTH_CODE_SECRET`, `AUTH_ENFORCE_APPCHECK` |
| `onMailQueued` | create of a mail entry | `mail` | render and send the mail | `MAIL_API_KEY`, `MAIL_FROM`, `MAIL_PROVIDER` |
| `publishAnnouncement` | callable | `feed` | an editor publishes news ([Feed](#feed)) | App Check list |
| `retractAnnouncement` | callable | `feed` | an editor retracts news | App Check list |
| `composeFeedScheduled` | every 30 minutes | `feed` | rebuild `feed/current` | `FEED_EVENTS_URL` |
| `onAnnouncementWrite` | write of an announcement | `feed` | rebuild `feed/current` | `FEED_EVENTS_URL` |
| `syncRoomsScheduled` | 8:00, 11:00, 14:00, 17:00 and 20:00 Almaty time | `rooms` | rebuild `roomSchedule/current` ([Classrooms](#classrooms)) | none |

The four schedules (`composeFeedScheduled`, `retryAccountEvents`, `sweepDeletedUsers` and
`syncRoomsScheduled`) create one Cloud Scheduler job each on deploy.

### Switches and secrets

Secrets are Secret Manager secrets, and must exist in a project before functions that declare
them are deployed there. Switches are environment values in a git-ignored env file in
`functions/`: `functions/.env` or `functions/.env.<project id>`. A change needs a functions
deploy. `functions/.env.example` lists the switches and mail settings.

| Name | Kind | Default | Meaning |
|------|------|---------|---------|
| `MAIL_API_KEY` | secret | none | mail provider key |
| `AUTH_CODE_SECRET` | secret | none | HMAC key for email codes |
| `ACCOUNT_EVENTS_SECRET_<MODULE>` | secret | none | signs one module's account events |
| `MAIL_FROM` | value | none | sender address |
| `MAIL_PROVIDER` | value | `resend` | `console` logs instead of sending, refused on production |
| `APPCHECK_ENFORCED` | switch | empty | callable names, comma-separated, `*` for all; a rejected call gets `failed-precondition` with reason `app-check` |
| `AUTH_ENFORCE_APPCHECK` | switch | on | `off` lets the email code callables accept calls without App Check |
| `AGG_INCREMENTAL` | switch | `off` | `on` uses the incremental ledger |
| `AGG_SHADOW_PERCENT` | switch | `0` | share of users checked against the ledger while it is off |
| `DELETE_REQUIRES_RECENT_AUTH` | switch | `off` | `on` requires a sign-in from the last 5 minutes to delete an account; off while older app versions cannot re-authenticate |
| `GROUP_BLOCKED_WORDS` | value | empty | words, comma-separated, that group names and descriptions may not contain; empty filters nothing |
| `ACCOUNT_EVENT_TARGETS` | value | `[]` | modules that receive account events |
| `FEED_EVENTS_URL` | value | empty | public event list; empty means announcements only |

Send a test email (owner command, with the three mail variables in the environment):

```bash
(cd functions && npm run build && npm run mail:test -- --to <address> --template verify --locale en)
```

### Email and codes

Transactional email (`functions/src/mail/`) renders the `verify`, `reset` and `passwordChanged`
templates in EN, RU and KK. Callers send through `MailSender`, or queue with `enqueueMail` when
they must not wait for delivery. A delivered entry is deleted. A failed one is stripped of its
address and code.

Email codes (`functions/src/auth/`) replace Firebase's email links. A code lives 10 minutes,
allows 5 attempts and a resend after 60 seconds; it is stored only as an HMAC keyed by
`AUTH_CODE_SECRET` in `authCodes`, with fixed-window counters in `authRateLimits` and one
`authAudit` row per call that passes the input checks (hashes only). The reset request answers
the same whether or not the account exists and sends through `mailQueue`; the verification send
is inline. Errors carry `details.reason` for the client. The per-IP limits are secondary to App
Check and key on the last `X-Forwarded-For` entry, the one Google's front end appends; the
caller can forge the entries before it. Trailing entries that are never the client are skipped: Google's front end
(`35.191.0.0/16`, `130.211.0.0/22`), private (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`,
`fc00::/7`), link-local (`169.254.0.0/16`, `fe80::/10`) and loopback (`127.0.0.0/8`, `::1`).
Each instance logs `forwarded_for_shape` once, with no addresses: `hops` (entries in the
header), `skippedTail` (entries skipped) and `keyedPublic` (whether the keyed entry is a public
address). After a deploy, check in the logs that `keyedPublic` is `true` and that a request sent
with a forged header shows one more hop; if not, the keyed entry is not the client. A send is
limited to 400 an hour and 1,000 a day per IP, a check to 600 an hour, because a campus shares a few
addresses behind its NAT. Verification and reset each have their own cap of 2,000
sends a day, which a caller who gets past App Check can use up for that flow only. The cap
is split over 10 counter documents of 200 so a burst does not contend on one document. A send
starts at a random one and moves to the next when it is full, so only a full set refuses. The three reset callables also consume the App
Check token and refuse a reused one with reason `app-check`, so the client calls them with
limited-use tokens.

### Aggregates

`AGG_INCREMENTAL=on` switches the two aggregate triggers from the full recompute to a per-user
ledger in the private `users/{uid}/aggState/v1`, which costs about 4 reads per event instead of
about 111. While it is `off`, `AGG_SHADOW_PERCENT` (0 to 100) also runs that share of users
through the ledger without publishing and logs `aggregate_shadow_mismatch` when its payload
differs.

The stats document (`groups/{gid}/aggregates/{uid}` for each of the user's groups and
`users/{uid}/aggregates/statistics`) holds the profile fields, `totals` (today, the week since
Monday, the calendar month), `dailyBreakdown` (35 local days, all visible courses together) and
`lastStudyDate`. A public group's aggregates are readable by any signed-in user, so course names never go
there: `users/{uid}/aggregates/courseBreakdown`, which only the owner and co-members may read,
holds `timezoneOffsetMinutes`, `courses` (`id`, `name` cut to 100 characters, `colorValue` of
each visible course with seconds in the window, sorted by id) and `courseDaily` (`date`,
`courseId`, `seconds` per course and day with seconds, sorted by date then course, only the 35
days ending today). A course is visible when it exists and is neither `deleted` nor
`hiddenFromLeaderboard`; days are the owner's local days by session start. A reader treats a
missing document or a missing `courseDaily` as empty and filters `courseDaily` by date itself.
At 30 courses studied every day the breakdown is about 70 KB; the stats document stays under
4 KB. Both are written in the same transaction; the ledger path writes each one only when its own
hash changes, so a rename rewrites only the breakdown.

A full rebuild, which happens on a timezone change or after 7 days, reads the memberships, the
profile, every course and every session of the 35-day window: about 111 documents for a user with
a few courses and three sessions a day.

Bounds, in `functions/src/aggregates/`: a session counts only once its local day has come, a day
holds at most 86,400 s (also per course in `courseDaily`), `name` is cut to 100 characters and
`timezoneOffsetMinutes` is clamped to -720 to 840. The 35-day read keeps only the newest 2,000
sessions up to today (`MAX_WINDOW_SESSIONS`), so one legacy event reads at most that many, and
the ledger keeps at most 2,000 entries (about 200 KB, far below the 1 MiB document limit), newest
days first. A session dated after today is counted once its day comes; after a rebuild, which
reads only up to today, it is in the ledger again only when its own document changes or at the
next rebuild, so it can show up to 7 days late. The legacy path reads the courses and sessions
before its transaction and the memberships inside it, so a group just left is not written again.
The two aggregate triggers, `onGroupMemberDelete` and `onUserDeletionRequested` retry on failure
and drop an event more than 1 hour old (`stale_event_dropped`). A retried `onGroupMemberDelete`
does nothing once the member document exists again. No aggregate event writes a log line.

Rollout and rollback of the course breakdown: the state stays at version 1 and has optional
`labels` (the visible courses' names and colours) and `breakdownHash`. A state without them costs
one read per course on its next event, not a full rebuild, and the stats hash keeps its old
form, so the group documents are not rewritten. During a rollout an old instance rewrites the
state without these fields and the next new instance reads the courses again, so deploy
`onStudySessionWrite` and `onCourseWrite` together. After a rollback the old code leaves every
`courseBreakdown` document frozen; delete them at once with
`functions/scripts/delete_course_breakdowns.js` (owner command; `GCLOUD_PROJECT` required, it
only counts without `--apply`), so readers fall back to the empty case and a course hidden after
the rollback does not stay visible to co-members.

### Group search

`onGroupWrite` keeps `searchTerms` on every group: the lower-case beginnings of its name from each
word on, at most 24 characters long, with punctuation read as a gap. The app asks for public groups
whose `searchTerms` contain what was typed, which needs the index on `visibility`, `searchTerms` and
`name`. It also asks by the start of the name, as versions before it do, so groups without the field
are still found and a missing index only narrows the result. `backfill_group_search.js` gives the
field to groups nobody has written since.

### Group text filter

Group names and descriptions are user content. `onGroupWrite` checks both after every write of a
group against `GROUP_BLOCKED_WORDS`.

- Entries are comma-separated single words (letters, marks and digits). An entry with a space or
  punctuation fails the deploy. The list is kept only in the git-ignored env file.
- Matching is by whole word and ignores case, so `class` does not match `classes`: list each
  form to block. Compatibility characters are normalised, and invisible characters and
  uncomposed combining marks are dropped. Look-alike letters of another alphabet and spaced-out
  letters are not caught.
- A blocked field goes back to the value it had before that write. When that value is missing or
  blocked too, the name becomes `Group` and the description is emptied. The log entry
  `group_text_replaced` has the group id and the fields, never the text.
- It is a trigger and not a callable because 1.0.3 and 2.0.0 create and rename groups with
  direct writes. A callable would filter only if the rules refused those writes, which would
  break both. The cost is that the blocked text is stored, and visible, until the trigger runs,
  and that the writer gets no error.
- A group stored before a word was listed is checked at its next write, such as a join, a leave
  or an edit.
- Two limits are accepted. A name blocked on create falls back to the English literal `Group` in
  every language. After two close writes the earlier clean name can be lost: when both are
  blocked, the second can be handled first, and its earlier value is blocked too, so the name
  becomes `Group`.
- Complaints go to the support address, which the Groups tab shows.

### Account deletion

The client re-authenticates with the password, then `deleteAccountCallable` disables the Auth
user, revokes its refresh tokens and creates `deletedUsers/{uid}` (`pending`, no expiry).
`onUserDeletionRequested` runs `purgeUser`: it leaves every group the way `leaveGroup` does, so an
owned group passes to another member and is deleted only when nobody can take it. Then it removes
`users/{uid}` and its subtree, nudges, the user's invites in the groups it belonged to (`groups/*/invites/{uid}`; one
in another group is not found without a scan, and nothing writes invites), `email_index`,
`authCodes`, `publicProfiles`, `groupIndex`, the Auth user, then `accountEvents/deleted_{uid}` for
module backends, and marks the marker `done` with `expiresAt` 30 days later. Every step is
idempotent; a second call while `pending` sets `retryRequestedAt` and runs the purge again.
Triggers never re-create a user's documents: they `update` and stop on a missing document.
`sweepDeletedUsers` runs daily: it deletes, once more, the subtree and mirrors of users purged
more than 2 hours earlier, because another device's ID token stays valid for up to an hour, and
runs `purgeUser` again for markers still `pending` 2 hours after `requestedAt`, oldest first
(100 of each per run, and it starts no new marker after 7 minutes; the rest waits a day). A
purge that keeps failing logs `user_purge_failed` with the step on every run and keeps its
marker. Until the purge finishes the same email cannot sign up again.

Kept after the purge, as records of what happened: `authAudit` rows (hashes only, 90-day TTL),
`roleAudit` entries naming the uid (one year, [audit retention](#audit-retention)),
`authorUid` on announcements the user published, and `accountEvents/deleted_{uid}` (90 days
after delivery).

### Audit retention

Two collections that keep a uid expire by TTL on `expiresAt`:

| Collection | `expiresAt` | Set by |
|------------|-------------|--------|
| `accountEvents` | 90 days after the run that found every listed module delivered | `deliverPending` |
| `roleAudit` | 365 days after the entry | `setUserRoles` |

A `pending`, `failed` or `unrouted` event has no `expiresAt` and stays until it is delivered. A
module restored from a backup older than 90 days cannot have later deletions replayed from
`accountEvents`.

Records written without the field are given one by an owner command (needs
`GOOGLE_APPLICATION_CREDENTIALS`; it refuses to run without `GCLOUD_PROJECT`, prints the target
and only counts without `--apply`). It counts an event from its last successful post and an
audit entry from its `at`, so records already past their period are removed soon after:

```bash
(cd functions && GCLOUD_PROJECT=<project id> node scripts/set_audit_expiry.js)
```

AI course analysis is paused: its callable has been removed and the app shows a coming-soon
screen.

## Module backends

Each campus module runs as a separate backend in its own repository, which describes it in
detail. No database is shared between them or with NUmer. Each answers a health check on
`/health/ready`. The app reaches one at the `baseUrl` of its flag.

| Module (flag) | Backend repository | Identity mode | Roles claim | Account events handler, under its `backend/` | What it stores |
|---------------|--------------------|---------------|-------------|----------------------------------------------|----------------|
| GPA (`gradus`) | [Gradus](https://github.com/anxchywl/Gradus) | `AUTH_ADAPTER=firebase`, `FIREBASE_PROJECT_ID` | `gradus:operator` | none | nothing, the service is stateless; grades are NUmer data |
| Events (`events`) | [EventsBot](https://github.com/anxchywl/EventsBot) | `FIREBASE_AUTH_ENABLED=true`, `FIREBASE_PROJECT_ID` | `events:admin` | `app/web/routers/account_events.py` | PostgreSQL (users, events and moderation), Redis for sessions and caches |
| Marketplace (`muto`) | [Muto](https://github.com/anxchywl/Muto) | `AUTH_ADAPTER=firebase`, `FIREBASE_PROJECT_ID` | `muto:admin` | `app/api/account_events.py` | PostgreSQL and S3-compatible object storage for images |
| Piano room (`clavis`) | [Clavis](https://github.com/anxchywl/Clavis) | `AUTH_ADAPTER=firebase`, `FIREBASE_PROJECT_ID` | `clavis:operator` | `app/api/account_events.py` | SQLite (bookings, booking requests, weekly limits) |

- A backend with an account events handler reads its secret from `ACCOUNT_EVENTS_SECRET`.
- Muto filters listing text with `LISTING_BLOCKED_WORDS`; while it is empty nothing is filtered.
  Its production configuration also requires the object storage settings.
- Gradus is optional for GPA: without a base URL grades work and syllabus import is not offered.
  An imported file is read by a third-party model through the backend
  ([what users see](PRODUCT.md#gpa--gradus)).

## Identity

A module backend takes the NUmer user's Firebase ID token as the bearer token and verifies it
itself with `numer_identity` (`backend/numer_identity/`), which checks:

- an RS256 signature made by one of Google's public signing keys
- the issuer and audience of the configured Firebase project
- the expiry, issue and sign-in times, with 30 seconds of leeway
- a subject of 1 to 128 characters, which is the Firebase uid
- no tenant, and a sign-in provider other than `anonymous` or `custom`
- a verified email address, unless the backend turns that check off

It holds no Firebase service account. The full table, the error codes and the key caching are in
its [README](../backend/numer_identity/README.md).

A backend installs the library as a git dependency with that subdirectory, pinned to a tag
`identity-v<version>`, so its image build needs `git`
([install](../backend/numer_identity/README.md#install)).

The project id is backend configuration. The staging project has its own, so its tokens carry a
different issuer and audience, and a backend accepts the tokens of one project only.

In the app, modules get tokens only from `ModuleSession` (`lib/core/identity/`), bound to the
account the module opened for. A refresh that fails on the network or a rate limit only reports
failure; it signs out only when the token or the user is gone (`user-token-expired`,
`user-disabled`, `user-not-found`, `invalid-user-token`).

## Roles

Module roles live only in the `numer_roles` custom claim of the ID token, a list of strings. The
allowed values are defined in [roles.ts](../functions/src/roles/roles.ts), and any other value
grants nothing:

| Role | Grants |
|------|--------|
| `clavis:operator` | operator access in Clavis |
| `events:admin` | administration in EventsBot |
| `gradus:operator` | operator access in Gradus |
| `muto:admin` | administration in Muto |
| `numer:admin` | assigning roles |
| `numer:editor` | publishing and retracting news announcements |

The first administrator is created locally (owner command, needs
`GOOGLE_APPLICATION_CREDENTIALS`; the script refuses to run without `GCLOUD_PROJECT` and prints
the target):

```bash
(cd functions && GCLOUD_PROJECT=<project id> npm run roles:set -- --uid <uid> --roles <comma list> --dry-run)
```

Without `--dry-run` it writes. Afterwards administrators call `setUserRoles`, which requires
`numer:admin` in both the caller's token and their current claims, refuses to remove the
caller's own `numer:admin` and answers `not-found` for an unknown uid.

A change reaches a client on its next token refresh. Removing a role also revokes the user's
refresh tokens, but an ID token issued earlier keeps the role for up to 1 hour in a module
backend that gives `numer_identity` no `revocation_check`.

The Events bot has no token to read, so its backend remembers for 14 days that a linked user holds
`events:admin`. It renews that when they open Events and forgets it at their next request without
the role, or when they unlink. Someone who lost the role and never opens Events can decide in the bot
until those days pass; the Events database column `users.moderates_until` ends it at once.

`setUserRoles` logs each call to `roleAudit`, which clients cannot access and which expires
after a year ([audit retention](#audit-retention)). The entry is written
after the claims change, so a failed write leaves that change unlogged, and the script writes no
entry.

## Account events

A deleted NUmer account must be deleted in every module backend too
(`functions/src/account/`). The purge creates `accountEvents/deleted_{uid}`
(`{type, issuer, subject, occurredAt, status, nextAttemptAt}`), and the functions deliver it to
each target. The scheduled run also takes `pending` events that have no `nextAttemptAt`.

- Targets: `ACCOUNT_EVENT_TARGETS` in the git-ignored `functions/.env.<project id>`, a JSON list
  of `{"module": ..., "url": ...}` with `module` one of `clavis`, `events` or `muto` and an
  `https` URL (`http` to `127.0.0.1` or `localhost` in the emulator only). The URL is the
  module's `/internal/v1/account-events`. An invalid value fails the deploy.
- Secrets: `ACCOUNT_EVENTS_SECRET_<MODULE>`, one per module, with the same value in the module's
  `ACCOUNT_EVENTS_SECRET`. The two functions declare only the secrets of listed modules, so
  create a module's secret before listing it, then deploy functions. A deploy fails while a
  declared secret is missing.
- Request: `POST <url>` with `{"id", "type", "issuer", "subject", "occurredAt"}` (ISO 8601) and
  the header `X-Numer-Signature: t=<unix seconds>,v1=<hex>`, where the hex is
  `HMAC-SHA256(secret, "<t>.<raw body>")` and `t` is the time of that attempt. `type` is
  `account.deleted`; `account.disabled` is defined but not sent yet.
- Any 2xx answer within 10 seconds is success. A redirect is not followed and counts as a
  failure.
- Retries wait 15 minutes, 30 minutes, 1 hour, 2 hours, 4 hours, then 6 hours, rounded up to the
  15 minute schedule. At the first failed attempt 72 hours or more after `occurredAt` the target
  and the event become `failed` and `account_event_delivery_failed` is logged once per target. A
  failed event is not retried automatically.
- Alert: create a log-based alert in Cloud Logging on `account_event_delivery_failed` (and on
  `user_purge_failed`) that notifies the owner. After fixing the module, requeue the failed
  events; this lists them and changes nothing until `--apply` is added (`--id <event id>` for one, `--limit <n>`, default 100):

```bash
(cd functions && GCLOUD_PROJECT=numer-60744 node scripts/requeue_account_events.js)
```

  A requeued event gets `requeuedAt` and a new 72-hour window from it, and only its failed
  targets are sent again.
- Progress is kept per module under `deliveries.<module>`. An event processed while no target is
  listed becomes `unrouted` and `account_event_unrouted` is logged. It is kept but never sent
  automatically, so list a module before it stores user data. An event already `delivered` to
  other modules is not sent to a module added later.

A module handler verifies the signature over the raw body with
[`numer_identity.verify_account_event`](../backend/numer_identity/README.md#account-events)
(5 minute tolerance), treats `id` as an idempotency key, answers 2xx for an event it has already
processed, and for that `issuer` and `subject` deletes the data on `account.deleted` and only
blocks access on `account.disabled`.

## Feed

News (`functions/src/feed/`): the callables require `numer:editor` in both the caller's token and
their current claims, and write `announcements/{id}`, the source of truth: `title` (EN, optional
RU and KK, at most 100 characters each), optional `body` (400 each), `pinned`, optional `link`
(`https`, ASCII, at most 300 characters) and `expiresAt` (at most 365 days ahead),
`publishedAt`, `authorUid` and `retracted`. `publishAnnouncement` takes an optional `requestId`
(8 to 64 letters, digits, `_` or `-`): a call that repeats one for the same editor returns the
first call's id and writes nothing.

Without the app, an editor script does the same (owner commands, need
`GOOGLE_APPLICATION_CREDENTIALS` and `GCLOUD_PROJECT`; `--dry-run` is optional):

```bash
(cd functions && GCLOUD_PROJECT=<project id> npm run feed:publish -- --file <json> --dry-run)
```

```bash
(cd functions && GCLOUD_PROJECT=<project id> npm run feed:publish -- --retract <id> --dry-run)
```

The script publishes a file once: its request id defaults to a hash of the file, so running the
same file again prints the first id and writes nothing. `--request-id <id>` publishes the same
file again under a new id.

The composer writes the one document clients read, `feed/current` (`items`, `composedAt`,
`eventsOk`): at most 30 items, the newest two pinned announcements first, then newest first by
`publishedAt`. Retracted and expired announcements are left out, and an expired one leaves on the
next run. The items stay within 96 KB of JSON: past that, the oldest unpinned ones are left out.

Events come from the Events backend's public list at `FEED_EVENTS_URL`, a URL up to and including
`/api/events`; empty means announcements only. Ended and past events are left out, as are events
with a title or location over 100 characters or a token that is not 1 to 64 letters, digits, `_`
or `-`. An event's `publishedAt` is when the composer first saw it, kept in the server-only
`feedState/events` until the event starts (at most 300 events). If the list cannot be read, the
previous events stay and `eventsOk` is `false`. The composer reads and writes in one transaction,
and a run whose fetch is older than the stored one leaves the events as they are.

News is hidden in the app for now, so no client reads the document. `lib/features/news/` reads
`feed/current` from the server only, keeps the items in the order written and caches them in
`SharedPreferences` (`news_feed_v1`), at most every 30 minutes unless asked by hand.

## Classrooms

`syncRoomsScheduled` (`functions/src/rooms/`) reads the registrar's public course schedule, one Excel
97 file per term, for the first two terms the page lists, with the ten seconds between requests the
site asks for. It writes `roomSchedule/current`: `data`, a JSON string with the terms, their rooms and
the hours of their classes, and `checkedAt`. Teachers and course names are not kept. A run without
changes only moves `checkedAt`. A file with other columns, with fewer than 20 rooms or with under 70 %
of the rooms or classes stored before fails the run, and the stored copy stays.

The file knows classes, not bookings: those show only to a signed-in student on the portal, so the
app never calls a room free. Nothing here signs in anywhere, and no student's password or session is
ever asked for.

| By hand | When | Where |
|---|---|---|
| breaks and exams | once a year, from the registrar's calendar | `functions/src/rooms/calendar.ts` |
| rooms open to booking | once a term, from the list on the portal | `functions/src/rooms/portal_rooms.ts` |
| the copy that ships with the app | before a release | `assets/rooms/schedule.json`, written by the command below |

```bash
(cd functions && npm run rooms:snapshot)
```

The app (`lib/features/rooms/`) shows the newest of the shipped copy, the Firestore cache and the
server, asks again every hour while it is open, and counts in campus time (UTC+5) whatever the
phone's zone.

## Flags and base URLs

### Remote flags and minimum build

`config/app` is edited only in the console or with the Admin SDK:

```text
minSupportedBuild: int
modules: { <id>: { enabled: bool, rollout: 0..100, allow: [uid], minBuild: int, baseUrl: string } }
```

A module is visible when `enabled`, the app build is at least `minBuild`, and the uid is in
`allow` or its stable hash modulo 100 is below `rollout`. A missing document or field turns
modules off, and a module entry with a field of the wrong type is ignored. A build below
`minSupportedBuild` shows only the update-required screen. This binds only versions that contain
the check. The gated features are the `gradus`, `clavis`, `events`, `muto` and `rooms` modules.

`baseUrl` is optional, the `https` address of a module backend. Any other value counts as absent
and the entry is kept; so does an address with user info, a query or a fragment. `gradus` without
one works and offers no syllabus import, and `rooms` needs none. `clavis`, `events` and `muto` stay hidden without one.
Staging and production each set their own.

Open a flag in steps: `allow` with the owner's uid, then `rollout` 10, 50 and 100. A module that
stores user data is listed in [account events](#account-events) first.

`AppConfigService` (`lib/core/config/`) starts from the copy cached on the device and never delays
startup. It reads the document from the server when a user is signed in at launch, on sign-in
and on resume, at most once in 6 hours after a successful read. While the update-required screen
is shown it reads again on every resume and every 60 seconds while the app is visible, without
that limit, and the screen closes as soon as the build is allowed.

## Notifications

| Notification | Sent by | Opens |
|--------------|---------|-------|
| Study session and goals | local, `lib/core/notifications/` | Study |
| Group nudge | push from `sendNudge` | Groups |
| Piano booking reminder | local, `lib/features/clavis/` | `/module/clavis` |
| Piano booking opens, weekly | local, `lib/features/clavis/` | `/module/clavis` |
| Event reminder | local, `lib/features/events/` | `/module/events` with `eventToken` |

The user's switches are described in [PRODUCT.md](PRODUCT.md#notifications).

### Notification taps

A notification names its screen as `{"route": "/...", "args": {"<key>": "<string>"}}`, `args`
being optional. A local notification carries that JSON as its payload. A push carries `route`
and, when there are arguments, `args` (the object as a string) in `data`; `sendNudge` sends both.
`uid` in `args` names the account the notification is for (nudges, piano and event reminders):
with another account signed in the tap opens Home. The routes are
`/tab/<home, habits, study, groups, campus>` and `/module/<id>`, which selects the module's tab when it has one; `/module/events` takes
`eventToken`. Any other payload only opens the app.

`NotificationTaps` (`lib/core/notifications/`) keeps the latest tap until the shell is mounted and
no profile prompt or notification permission sheet is open, then
`lib/app/shell/notification_routing.dart` opens it. Every account change drops it, except the session restore at launch. A module that is
not visible opens its section's tab. Only `Notifs.init` initialises the local notifications
plugin, a second call would replace the tap callback. On iOS `AppDelegate` is the notification
center delegate, so taps reach both notification plugins.

## Operations

Scripts in `infra/` that the owner runs. Each README owns the details, arguments and install
steps.

| Operation | Where | What it does |
|-----------|-------|--------------|
| Backups | each module repository | the module's own backup job; NUmer only tests them |
| Restore test | `infra/backup/` ([README](../infra/backup/README.md)) | proves that module backups restore; see its README |
| Monitor | `infra/monitor/` ([README](../infra/monitor/README.md)) | checks the module APIs, backup age and the restore-test log, posts alerts to a webhook and pings an outside heartbeat |
| Host hardening | `infra/host/` ([runbook](../infra/RUNBOOK.md)) | audits the host and applies one hardening step at a time |
| Deletion drill | `infra/deletion-drill/` ([README](../infra/deletion-drill/README.md)) | read-only checks that a deleted account is gone from Firebase and the module databases |

The Firebase half of the deletion drill (owner command):

```bash
(cd functions && GCLOUD_PROJECT=<project id> node scripts/deletion_drill.js --uid <uid>)
```

Standing duties: read the monitor's alerts (a restore test older than 8 days is one), and restore
one backup from the offsite copy each month.

## Native platforms

- **iOS** (`ios/`): includes the Session Live Activity widget extension
  (`ios/SessionLiveActivityExtension/`) and shared attributes (`ios/Shared/`), owned by the
  `sessions` feature.
- **Android** (`android/`): adaptive launcher icons, Java 17 with core library desugaring;
  `minSdk` follows `flutter.minSdkVersion`.
- **macOS** (`macos/`): uses the iOS Firebase options.

Web, Windows and Linux have no Firebase options and are not supported. Native project files
(`Podfile`, the Xcode projects, Gradle files and the Firebase config files) are tool-owned; do not
restructure them.

## Localization tooling

`flutter gen-l10n` (configured in `l10n.yaml`) generates `lib/l10n/app_localizations*.dart` from
`lib/l10n/app_en.arb` (template), `lib/l10n/app_ru.arb` and `lib/l10n/app_kk.arb`. Read strings
through `AppLocalizations.of(context)`; the generated Dart is not edited.

```bash
flutter gen-l10n
```

Key parity and copy rules, both part of `verify.sh`:

```bash
dart run scripts/check_arb.dart
```

```bash
./scripts/check_copy.sh
```

## Key files

- App shell: `lib/app/` (startup `lib/app/bootstrap.dart`, root widget `lib/app/numer_app.dart`,
  tabs `lib/app/shell/shell_tabs.dart`)
- App state: `lib/app/app_state.dart`
- Local storage and sync: `lib/core/data/storage.dart`, `lib/core/data/sync_service.dart`
- Remote flags: `lib/core/config/`
- Module registry and session contract: `lib/app/modules/`, `lib/core/modules/`,
  `lib/core/identity/`
- Upcoming items (device-local, cleared on sign-out and account deletion): `lib/core/upcoming/`
- Notifications: `lib/core/notifications/`
- Crash reporting: `lib/core/observability/`
- Design tokens and components: `packages/numer_ui/` ([DESIGN.md](DESIGN.md))
- Backend: `functions/src/`, `firestore/firestore.rules`, `firebase.json`
- Performance budgets and measuring scripts: [PERFORMANCE.md](PERFORMANCE.md)
