# AGENTS.md

NUmer is a Flutter app that hosts four campus modules behind one account, with Firebase Cloud
Functions, host scripts and a small Python library for the module backends. This file says how
to change it safely. Its rules are binding. Read it first, then the doc that owns your subject.

## Sources of truth

Each subject has one owner. Change it there and link to it from anywhere else.

| Doc | Owns |
|-----|------|
| `AGENTS.md` | rules for contributors, the repository layout, dependency rules, modules, known debt, gotchas |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | the parts, the layers and how data and sync work |
| [docs/INFRASTRUCTURE.md](docs/INFRASTRUCTURE.md) | commands, environments, the data model, functions, operations |
| [docs/PRODUCT.md](docs/PRODUCT.md) | what the app does |
| [docs/DESIGN.md](docs/DESIGN.md) | the design language: tokens, components, layouts, states, copy |
| [docs/PERFORMANCE.md](docs/PERFORMANCE.md) | performance budgets and baselines |
| [docs/TERMS.md](docs/TERMS.md) | the terms of use accounts accept |
| [README.md](README.md) | the introduction and links |

## Verify before reporting

Run `./scripts/verify.sh` and report its real output. A task is not done until it passes. Its
header lists what it does not run.

| Not in `verify.sh` | Run it when you change |
|--------------------|------------------------|
| `cd functions && npm run test:emulator` (needs Java 21) | functions or Firestore rules |
| `./backend/numer_identity/scripts/verify.sh` (needs `uv`) | the identity library |
| `./scripts/check_size_budget.sh` (needs release signing, CI runs it) | dependencies, assets or a module |
| device builds, startup measurement, deploys | see [run](docs/INFRASTRUCTURE.md#run), [release](docs/INFRASTRUCTURE.md#release) and [deploy order](docs/INFRASTRUCTURE.md#deploy-order) |

## Repository layout

```
lib/
  main.dart        # entrypoint only, calls startApp()
  app/             # app shell specific to NUmer
  core/            # cross-cutting infrastructure (side effects, singletons)
  shared/          # pure reusable UI, no business logic, no feature imports
  features/        # the product, one self-contained folder per domain
  l10n/            # ARB files and generated localization, never edit the generated Dart
packages/numer_ui/       # design tokens and components, shared with modules
backend/numer_identity/  # python verifier for module backends
functions/               # Cloud Functions (TypeScript)
firestore/               # security rules and indexes
hosting/                 # the page behind group invite links
infra/                   # scripts the owner runs on the module host
scripts/                 # checks, measurements and environment scripts
```

- `lib/app/`: composition root. `bootstrap.dart` (startup and providers), `numer_app.dart`,
  `auth_gate.dart`, `routes.dart`, `shell/` (tabs, navigation bars, notification routing),
  `modules/` (registry, `openModule`), `launch/` (the picture above both loaders,
  [design](docs/DESIGN.md#73-launch)) and `app_state.dart`.
- `lib/core/`: `app_icon/` (the icon in the accent), `campus/` (the campus clock and days), `config/` (remote flags, minimum build, About links), `data/` (`entities/`, `storage/` on Hive and `sync/` with Firestore),
  `feedback/` (sounds and vibration of a touch), `identity/` (ID tokens, `ModuleSession`), `links/` (invite links, the one waiting to open and `openOutside`),
  `modules/` (`ModuleDescriptor`), `navigation/` (which tabs stand in the bar),
  `notifications/`, `observability/` (crash reporting), `upcoming/` (items modules put on
  Home), `firebase_options.dart`, `startup_metrics.dart`.
- `lib/shared/`: domain-agnostic widgets. Anything that names a domain model or does I/O does
  not belong here.
- `packages/numer_ui/`: depends only on `flutter` and imports nothing from `lib/`. Modules
  depend on it by git tag (`numer-ui-v<version>`) and NUmer overrides it to the path, so a
  change here reaches modules when they move their tag. `compat.dart` is for code ported from
  `app_ui` ([migration](packages/numer_ui/MIGRATION.md)); the app does not import it.
- `backend/numer_identity/`: the one place module backends verify a NUmer bearer token
  ([identity](docs/INFRASTRUCTURE.md#identity)). Backends pin it by tag
  (`identity-v<version>`).
- `infra/`: restore test, monitor, deletion drill and host hardening
  ([operations](docs/INFRASTRUCTURE.md#operations)).
- Native code: `ios/SessionLiveActivityExtension` and `ios/Shared` belong to `sessions`.
  Native project files are tool-owned, do not restructure them.

### Features

| Kind | Folders under `lib/features/` |
|------|-------------------------------|
| Tab roots | `home`, `habits`, `study`, `groups`, `campus` |
| Domains | `auth`, `terms`, `account` (also `ShellHeader`, whose avatar opens Settings), `courses`, `sessions`, `stats`, `history` |
| Module hosts | `gradus`, `events`, `muto`, `clavis` |
| Modules without a package | `rooms`, `schedule` |
| Placeholder | `ai_analysis` (paused, coming-soon screen without an entry point) |
| Hidden | `connections` (built, not shown, see the marker in `lib/app/shell/shell_tabs.dart`), `news` (built, not shown: it needs a `FeedRepository` in `bootstrap.dart` and an entry point) |

A feature starts flat and has one barrel, `<name>.dart`, its public surface. Add `models/`,
`data/`, `screens/` or `widgets/` once a category reaches about 3 files. Tests mirror the tree
under `test/features/<name>/`; app smoke tests are in `test/smoke/`.

Functions: `functions/src/index.ts` only re-exports, one folder per area: `auth/`, `account/`,
`roles/`, `groups/`, `profiles/`, `aggregates/`, `nudges/`, `feed/`, `rooms/`, `mail/` and `shared/`
([what each function does](docs/INFRASTRUCTURE.md#cloud-functions-functionssrc)).

### Creating a feature

1. Add `lib/features/<name>/<name>.dart`, files flat beside it, and export the public surface.
2. Wire it in `lib/app/`: providers in `bootstrap.dart`, routes in `routes.dart` and
   `numer_app.dart`, tabs in `shell/shell_tabs.dart`.
3. Add tests under `test/features/<name>/`.
4. Reuse `shared/` and `core/`; never copy another feature's file.

## Dependency rules and the boundary test

Direction is `features -> core -> shared`. `test/boundaries/layer_boundaries_test.dart` checks
the imports:

| Importer | Rule |
|----------|------|
| `lib/shared/` | imports nothing from `core`, `features` or `app` |
| `lib/core/` | imports nothing from `features` or `app` |
| `lib/app/`, `lib/main.dart` | imports a feature only through its barrel |
| a feature | imports another feature only through its barrel, and from `app` only `app_state.dart` |
| a module package | keeps its own layering; the host imports its public entry only and it never imports the host |

`test/boundaries/allowlist.txt` lists the existing violations and may only shrink: a new one
fails the test, and so does a listed line that no longer occurs.

Work in one feature folder where you can, reading its barrel first. New shared UI goes in
`shared/`, new infrastructure in `core/`, and neither holds business logic. Use
`package:numer_app/...` imports across features and relative imports within one.

## Modules

A module is a row on the Study root or a panel on the Campus root that opens a pushed screen. GPA is no row: its figure
is on Study and Home and its assignments are in the course sheet, so it has a flag but no
`ModuleDescriptor`, and NUmer uses only the grade scale and the syllabus importer of its package.
The UI of a module is a package from its own repository, pinned by tag in `pubspec.yaml`. Classrooms
(`lib/features/rooms/`, flag `rooms`) and Schedule (`lib/features/schedule/`, flag `schedule`) are the
exceptions: they have no backend of their own, so their screens live in the app and each reads one
document [the timetable function](docs/INFRASTRUCTURE.md#classrooms) writes. The classes a student
chose are theirs, stored in Hive and synced like a course. Schedule never touches the courses of Study.

| Module | Repository | Package and tag | Host folder | Flag id | Needs a base URL | Account events handler, under its `backend/` |
|--------|------------|-----------------|-------------|---------|------------------|----------------------------------|
| GPA | [Gradus](https://github.com/anxchywl/Gradus) | `gradus_feature` `feature-v0.4.0` | `lib/features/gradus/` | `gradus` | no | none, the service holds no data |
| Events | [EventsBot](https://github.com/anxchywl/EventsBot) | `events_feature` `feature-v0.4.2` | `lib/features/events/` | `events` | yes | `app/web/routers/account_events.py` |
| Marketplace | [Muto](https://github.com/anxchywl/Muto) | `muto_feature` `feature-v0.4.2` | `lib/features/muto/` | `muto` | yes | `app/api/account_events.py` |
| Piano room | [Clavis](https://github.com/anxchywl/Clavis) | `piano_room_feature` `feature-v0.4.1` | `lib/features/clavis/` | `clavis` | yes | `app/api/account_events.py` |

Rules for every module host:

- No work at startup: no network call, storage read or controller before the module opens. The one
  exception is `MarketDeck` (`lib/features/muto/deck/`), which reads while its widget is on Home.
- `builder` returns a `NumerModuleScaffold`, or its `.bare` form when the feature brings its own
  header and way back (Events, Marketplace, Piano room). `openModule` pushes it above the tab bar, and the app closes
  it with every other pushed screen when the account changes. A campus module can be chosen as a tab in
  the settings; `ModuleTab` then hosts the same `builder`, and `ModuleOpener` selects that tab instead
  of pushing. Never call `openModule` from inside the shell directly.
- What stands in for missing content is wrapped in `NumerPending`, `ModuleCamera` takes no picture of it.
- Tokens come only from `ModuleSession` (`lib/core/identity/`), bound to the account the module
  opened for: `idTokenFor(uid)` for requests, `renewFor(uid)` when the backend rejects one.
  Both refuse once another account is signed in. Key module state on the uid, never the token.
- Write nothing once `ModuleSession.isCurrent(uid)` is false, including from callbacks that
  arrive after the module closed.
- Home "Upcoming": write items to `UpcomingStore` and schedule each reminder under
  `UpcomingStore.notificationIdOf(item.id, slot)`, up to `reminderSlots` of them, which `remove`
  and `clear` cancel. A row opens the visible module whose `id` equals the item's `moduleId`, on
  its `moduleItem` when it has one, and is not tappable without the module.
- A campus module that schedules reminders checks `CampusReminderSetting.isOn(uid)` before
  scheduling, and adds its id to the cancel set in
  `lib/core/notifications/campus_reminder_setting.dart`. What it schedules again when they are
  switched back on is wired in `lib/app/campus_reminders.dart` for events, while piano bookings
  follow the next loaded week. After a change of language it plans the piano reminders again
  (`speak`). The setting also keeps the weekly piano opening reminder, which is
  no Upcoming item.
- Each reminder carries a `NotificationPayload` with the module route and the account's `uid`
  ([notification taps](docs/INFRASTRUCTURE.md#notification-taps)). Routing is in
  `lib/app/shell/notification_routing.dart`.
- News is hidden. When it returns, its events open in Events through `openEventFromFeed`.
- No search: `ModuleDescriptor` has no `search` member.

## How to add a module

1. Release the package in its repository with a tag and add it to `pubspec.yaml` by that tag.
2. Create the host folder `lib/features/<module>/` with its barrel. Say there whether the
   module is online only.
3. Define its `ModuleDescriptor` in `lib/features/<id>/<id>_module.dart` (`id`, `title` and
   `subtitle` from the localizations, `icon`, `section` of `study` or `campus`, `flagId`,
   `builder`, optionally `preview`, a drawing for its Campus panel, and `isAnnounced`, which names it
   there as coming soon while its flag is off) and add it to `moduleRegistry` in `lib/app/modules/module_registry.dart`.
   Registry order is row order; update `test/app/modules/registry_order_test.dart`.
4. Gate it with `modules.<flagId>` in `config/app`
   ([flags](docs/INFRASTRUCTURE.md#remote-flags-and-minimum-build)). Set `needsBaseUrl` if it
   cannot work without a backend; it stays hidden until `modules.<flagId>.baseUrl` is an
   `https` address. The Campus tab appears once a campus module is visible.
5. If its backend stores user data, give it an account events handler first: add the module to
   the list in `functions/src/account/event_delivery.ts`, then its secret and target
   ([account events](docs/INFRASTRUCTURE.md#account-events)). A flag does not open to all users
   before the handler is live. Add any role to `functions/src/roles/roles.ts`.
6. Map its UI onto the design ([DESIGN.md section 9](docs/DESIGN.md#9-modules-how-app_ui-maps-onto-this)).
7. Add `test/features/<id>/<id>_lazy_start_test.dart`;
   `test/app/modules/lazy_start_coverage_test.dart` fails without it.
8. Check the [download size budget](docs/PERFORMANCE.md#budgets) per module.

## Offline-first contract

- UI never writes Firestore. Mutate Hive through `lib/core/data/storage/storage.dart` and its
  companions with `dirty = true` and a fresh `updatedAtMs`.
- `SyncService` (`lib/core/data/sync/sync_service.dart`) uploads asynchronously. A direct write
  breaks the sync sequence and causes loops or overwrite conflicts
  ([data flow](docs/ARCHITECTURE.md#how-a-change-travels)).

| Module | Network |
|--------|---------|
| GPA | works offline on NUmer's course, grade and semester records; only syllabus import needs a backend |
| Classrooms | works offline on the last timetable, a copy ships with the app; booking opens the university's sites |
| Schedule | works offline on the last timetable, a copy ships with the app; the chosen classes sync |
| Events, Marketplace, Piano room | online only |

## State and data models

- `lib/app/app_state.dart` is frozen: no new state goes into it. New state gets its own
  `ChangeNotifier` or service, created lazily.
- A change to state already in `AppState` loads it in `_performLoad` (called by `load()`),
  persists it to Hive or `SharedPreferences`, and calls `notifyListeners()`.
- A new model field updates the model's serialization (`toJson` and `fromJson`, and the remote
  mapping if it syncs) and stays compatible with stored data.
- Hive adapters are hand-written and positional. There is no `build_runner`, and
  `hive_generator` is not a dependency. Never renumber a `typeId` or reorder writes. A new
  field is an appended write and a guarded read. A new type takes the next free id, **23**,
  and a line in `test/core/data/type_ids_test.dart`.

| typeId | Class | File under `lib/core/data/entities/` |
|--------|-------|------------------------------|
| 10 | `LocalUserDoc` | `user_entity.dart` |
| 11 | `LocalCourse` | `course_entity.dart` |
| 12 | `LocalSession` | `entities.dart` |
| 13 | `LocalGoal` | `entities.dart` |
| 14 | `SyncStateEntry` | `entities.dart` |
| 15 | `LocalConflict` | `entities.dart` |
| 16 | `LocalHabit` | `habit_entities.dart` |
| 17 | `LocalHabitHistory` | `habit_entities.dart` |
| 18 | `LocalCourseGrade` | `grade_entities.dart` |
| 19 | `LocalAssignment` (embedded in `LocalCourseGrade`) | `grade_entities.dart` |
| 20 | `LocalSemester` | `grade_entities.dart` |
| 21 | `LocalHabitCategory` | `habit_category_entity.dart` |
| 22 | `LocalClassPlan` | `class_plan_entity.dart` |

## Backend and rules

[firestore/firestore.rules](firestore/firestore.rules) is the source of truth for access. Read
it before writing or reading a collection.

| Access | Collections |
|--------|-------------|
| Server only, denied to every client | `mailQueue`, `nudgeLimits`, `joinAttempts`, `groupInvites`, `authCodes`, `authRateLimits`, `authAudit`, `deletedUsers`, `accountEvents`, `announcements`, `feedState`, `roleAudit`, `users/{uid}/aggState` |
| Written by the server, readable by some clients | `groupIndex`, `publicProfiles`, `config`, `feed`, `roomSchedule`, `classSchedule` |
| Readable by co-members today | `users/{uid}/sessions`, `users/{uid}/courses` and `users/{uid}/aggregates`; only 1.0.3 still reads sessions and courses of others |

Until P1-08 any signed-in user can read `users/{uid}`, including the email. Until P5-04c
co-members can read sessions and courses.

- A new collection or subcollection, including one under `/users/{userId}/`, needs a rule and a
  rules test in `functions/test/rules/`.
- Functions are tested against the emulator; unit tests are in `functions/test/unit/`.
- A public group's aggregates are readable by any signed-in user, so course names never go there; they go
  to `users/{uid}/aggregates/courseBreakdown`.
- Behaviour switches are environment values listed in `functions/.env.example`
  (`APPCHECK_ENFORCED`, `AUTH_ENFORCE_APPCHECK`, `AGG_INCREMENTAL`, `AGG_SHADOW_PERCENT`,
  `DELETE_REQUIRES_RECENT_AUTH`, `ACCOUNT_EVENT_TARGETS`, `FEED_EVENTS_URL`,
  `GROUP_BLOCKED_WORDS` and the mail settings). Read
  [Cloud Functions](docs/INFRASTRUCTURE.md#cloud-functions-functionssrc) before changing a
  default: several wait for old app versions to disappear.
- No one working on a task connects to a server. Server work is delivered as scripts and a
  runbook the owner runs. Production deploys are the owner's.
- No file contains a server address. Loopback and emulator addresses are not server addresses.

## Identity and security

- The identity is the Firebase uid. A module backend never holds a Firebase service account;
  it verifies ID tokens with `backend/numer_identity/` and provisions users by issuer and
  subject, never by email.
- Module roles are only the `numer_roles` claim ([roles](docs/INFRASTRUCTURE.md#roles)).
  Backends compute them per request and do not store them. The one exception is Events: Telegram
  has no token, so it keeps for 14 days that a linked user moderates and their bot shows requests.
- App Check: the app activates it in release builds. The email code callables enforce it by
  default, other callables only when listed in `APPCHECK_ENFORCED`. Module backends do not
  check it.
- Never log an ID token, an email address, an email code, a password or a secret. Auth audit rows
  keep hashes only. Crash reports carry the uid and nothing else about the user.
- No secret in code or in `--dart-define`. Development mechanisms are refused when
  `APP_ENV=production`.

## Code style

| Topic | Rule |
|-------|------|
| Comments | only where the why is not obvious (see below) |
| Language | English for code, comments, docs and commits |
| Shape | follow the file's existing patterns; early returns; small single-purpose functions; short descriptive names; `lower_snake_case.dart` with `*_screen.dart`, `*_service.dart`, `*_sheet.dart` suffixes |
| Size | a source file stays under 400 lines and a function under about 60; split by responsibility |
| Leftovers | no debug prints, commented-out code, temporary variables or emoji |
| Errors | catch the specific failure you handle; never catch broadly or swallow |
| Scope | no unrequested features, abstractions, dependencies or error handling; edit existing files where possible |
| Secrets | none in code or `--dart-define` |
| Docs | each doc owns its subject once; a change that makes `AGENTS.md`, `README.md` or `docs/*` wrong fixes them in the same commit |

`scripts/check_file_size.sh` enforces the file limit. Files in
`scripts/file_size_baseline.txt` predate it and may only shrink; a commit that shrinks one
lowers its entry, and one that splits it away removes it. Never add a path to the baseline.

`scripts/check_doc_paths.sh` fails when `AGENTS.md`, `README.md` or `docs/*.md` names a
backticked repository path that does not exist; `scripts/check_doc_paths_test.sh` tests it.

### Comment style

Never explain what the code does; names and structure do that.

```dart
// good: host may not register our delegate, so the feature scopes its own
// bad:  This method loads the listings from the repository.
```

- one line, concise, all lowercase, no trailing punctuation
- keep real code identifiers in their true case (`pomodoroStart`, `LocalSession`)
- `//` only: no docstrings (`///`) and no multi-line comment blocks
- no commented-out code and no stream-of-consciousness notes
- fix existing comments only in files your task already edits

## Design

[docs/DESIGN.md](docs/DESIGN.md) is binding for every UI change, here and in modules.

- Use only its tokens and components, from `package:numer_ui/numer_ui.dart`. No new colour,
  radius, font or icon package. Every icon-only control has a tooltip or semantics label.
- `scripts/check_design.sh` counts banned patterns; `scripts/design_baseline.txt` may only
  shrink.
- A UI task delivers what [section 12](docs/DESIGN.md#12-what-a-ui-task-must-deliver) lists.

## Localization

- Every user-facing string exists in English, Russian and Kazakh, in `lib/l10n/app_en.arb`
  (template), `lib/l10n/app_ru.arb` and `lib/l10n/app_kk.arb`. Read it with
  `AppLocalizations.of(context)`; `flutter gen-l10n` regenerates the Dart.
- `verify.sh` checks key parity (`scripts/check_arb.dart`) and copy rules
  (`scripts/check_copy.sh`, from [DESIGN.md section 8](docs/DESIGN.md#8-copy)).

## Tests and coverage

- `flutter_test` with hand-written fakes, no mocking package. Tests mirror the source tree.
- Functions and rules are tested against the emulator.
- Tests under `test/time_zones/` need a fixed zone and skip in any other one.
  `scripts/check_time_zones.sh` runs them at UTC+5 and in a zone with clock changes.
- The coverage floor is in `scripts/coverage_floor.txt` and may only rise. It is the baseline
  rounded down, currently 0, so it enforces nothing: add tests for what you change anyway.
  Module repositories keep their own floors.
- CI also runs the emulator tests, the `infra/` script tests and a download size job against
  `scripts/size_baseline.txt` ([CI](docs/INFRASTRUCTURE.md#ci)).

## Commits

Conventional prefix (`feat`, `fix`, `refactor`, `docs`, `chore`, `test`), lowercase,
imperative, no period, subject line only, no trailers.

## Known debt

- **Layer violations**: the 9 lines of `test/boundaries/allowlist.txt`.
- **Files over the size limit**: the 10 entries of `scripts/file_size_baseline.txt`. The
  largest are `lib/app/app_state.dart`, `lib/core/data/storage/storage.dart`,
  `lib/features/groups/data/group_service.dart` and `lib/core/data/sync/sync_service.dart`.
- **Peer data**: the rules still let co-members read sessions and courses for 1.0.3. The member
  sheet reads only `courseBreakdown`.
- **Course minutes**: `totalMinutes` on a course is the last writer's across devices. Two
  devices that study the same course offline each push their own total. Increments need a
  pending delta per course, and 1.0.3 writes absolute values anyway.
- **Debug prints** remain in older files, for example `lib/features/auth/data/auth_service.dart`.

## Agent gotchas

- `dart format` runs over `lib` and `test`, and the check fails on any difference.
- Never run `./scripts/verify.sh` and `npm run test:emulator` at the same time in one
  checkout: `verify.sh` reinstalls the functions dependencies under the emulator suite.
- A plain `firebase emulators:start` runs as the production project and can load production
  secrets. Use `./scripts/start_emulators.sh`.
- `APP_ENV` and the native Firebase config files must be switched together
  ([environments](docs/INFRASTRUCTURE.md#environments)).
- `lib/core/firebase_options.dart` is edited by hand; regenerating it drops the staging options.
- The invite address `numer.web.app` is written in `lib/core/links/invite_link.dart`, the iOS
  entitlements, the Android manifest, `firebase.json` and the page;
  `test/core/links/invite_link_test.dart` fails when they differ.
- Only `Notifs.init` initialises the local notifications plugin; a second `initialize` call
  replaces the tap callback.
- Session notification ids come from a fixed hash
  (`lib/core/notifications/session_notification_ids.dart`); changing it strands scheduled ones.
- Setup, emulators, secrets and deploys are in
  [docs/INFRASTRUCTURE.md](docs/INFRASTRUCTURE.md); do not reinvent the commands.
