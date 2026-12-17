# NUmer

> One campus app for students: study tools that work offline, and campus modules behind one account.

![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20Android%20%7C%20macOS-blue)

**Download:** [App Store](https://apps.apple.com/kz/app/numer-app/id6759787785) · [Google Play](https://play.google.com/store/apps/details?id=app.anx.numer)

## What it is

NUmer puts a student's daily tools in one place: study timers, courses and goals, statistics, a
habit tracker and study groups with leaderboards. These work offline. The app keeps
data on the device first, syncs it with Firebase when there is a connection, and speaks English,
Russian and Kazakh.

It also hosts campus modules for GPA, events, a marketplace and piano room booking, all behind
one NUmer account. Each module's screens are a package from its own repository, and each is
switched on remotely. The stores may still carry an older version than the code described here
([status](docs/numer2/STATUS.md)).

## Modules

| Module | What it does | Status |
|--------|--------------|--------|
| [GPA](https://github.com/anxchywl/Gradus) | Semesters, assignments and GPA on the same courses as Study | behind a flag |
| [Events](https://github.com/anxchywl/EventsBot) | Browse campus events, set reminders and submit event requests | behind a flag |
| [Marketplace](https://github.com/anxchywl/Muto) | Students sell, swap or give away items | behind a flag |
| [Piano room](https://github.com/anxchywl/Clavis) | Book and release practice room slots | behind a flag |
| Classrooms | See which rooms have no classes now and go on to book one | behind a flag |
| Schedule | Your classes by day and week, and a builder that puts a week together | behind a flag |

## Documentation

Start with the architecture, then the doc for your task.

| Doc | What it covers |
|-----|----------------|
| [docs/PRODUCT.md](docs/PRODUCT.md) | What the app does, what works offline and who sees what |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | How it is built: the parts, the layers and how data syncs |
| [docs/INFRASTRUCTURE.md](docs/INFRASTRUCTURE.md) | How it is set up, built, run, deployed and operated |
| [AGENTS.md](AGENTS.md) | Rules for contributors, the repository layout, modules and known debt |
| [docs/DESIGN.md](docs/DESIGN.md) | The design language, implemented in `packages/numer_ui` |
| [docs/PERFORMANCE.md](docs/PERFORMANCE.md) | Performance budgets and baselines |
| [docs/APP_REVIEW.md](docs/APP_REVIEW.md) | Store review notes and Marketplace sign-off |
| [infra/RUNBOOK.md](infra/RUNBOOK.md) | Host hardening runbook |
| [docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md) | Privacy policy |

## Repository

```text
lib/        the Flutter app: app shell, core, shared widgets and features
packages/   numer_ui, the design tokens and components shared with modules
backend/    numer_identity, the token verifier for module backends
functions/  Cloud Functions (TypeScript) and owner scripts
firestore/  security rules and indexes
hosting/    the page behind group invite links
infra/      scripts the owner runs on the module host
scripts/    checks, measurements and environment scripts
test/       Flutter tests
env/        example environment defines
docs/       product, architecture, design and infrastructure
assets/     app icon, sounds and the timetables
android/    Android project
ios/        iOS project and the Live Activity extension
macos/      macOS project
```

## Getting started

You need:

- Flutter 3.38.5, the version [CI](.github/workflows/ci.yml) uses
- Node.js 22 for Cloud Functions
- Java 21 for the Firebase emulators
- the Firebase CLI

A clone does not include the Firebase config files. The app build reads `google-services.json`
in `android/app/` and `GoogleService-Info.plist` in `ios/Runner/`, and running against staging
or the emulators also needs `env/staging.json`, created from `env/staging.example.json`. See [environments](docs/INFRASTRUCTURE.md#environments) for where
the values come from, then [run against the emulators](docs/INFRASTRUCTURE.md#emulators).

## Verify

```bash
./scripts/verify.sh
```

The [script header](scripts/verify.sh) lists what it does not run.

## Contributing

Read [AGENTS.md](AGENTS.md) first; its rules bind people and AI assistants alike. Keep one task
to one branch, and write [conventional commits](AGENTS.md#commits).

## License and privacy

© NUmer. All rights reserved. Data and privacy terms are in the
[privacy policy](docs/PRIVACY_POLICY.md), published at
<https://anxchywl.github.io/NUmer/privacy/>.
