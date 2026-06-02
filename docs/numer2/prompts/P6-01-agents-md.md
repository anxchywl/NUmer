# P6-01: `AGENTS.md` for the superapp

**Recommended model:** sonnet   **Effort:** medium
**Risk:** low   **Est.:** 3 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** phase 5 merged

## Goal
Rewrite `AGENTS.md` so an agent with no other context can work safely in the finished
superapp: the binding rules, where everything lives, how modules plug in, and what never to
do. Earlier doc tasks patched it phase by phase; it now reads as a history of changes.

## Read first
- `AGENTS.md` (the current file, 290 lines), `README.md`, `docs/INFRASTRUCTURE.md`,
  `docs/PRODUCT.md`, `docs/DESIGN.md` sections 1 and 10, `docs/PERFORMANCE.md`
- `docs/numer2/DECISIONS.md` section F (conventions, binding), D-11, D-33, D-34, D-42, D-43
- `docs/numer2/RESEARCH.md` 11.2 (which doc owns which subject)
- `test/boundaries/` (the boundary test and `allowlist.txt`), `scripts/verify.sh` (header),
  `scripts/file_size_baseline.txt`, `scripts/coverage_floor.txt`
- `lib/app/modules/module_registry.dart`, `lib/core/modules/`, `lib/core/identity/`,
  `lib/core/upcoming/`, `lib/core/notifications/`, each `lib/features/*/` barrel
- `lib/core/data/entities.dart` and the grade adapters (typeIds 10 to 20)
- `firestore/firestore.rules` (the server-only block), `functions/src/index.ts`
- `pubspec.yaml` (the four module packages and their tags)

## Context
- Line numbers are from `main` at the commit that merges phase 5; read the files, do not
  trust numbers in this prompt.
- `AGENTS.md` owns: rules for contributors, the repository layout, the dependency rules,
  modules and how to add one, known debt, gotchas. It links to, and never repeats, commands
  (`docs/INFRASTRUCTURE.md`), product behaviour (`docs/PRODUCT.md`) and design (`docs/DESIGN.md`).
- Sections, in this order: purpose and that the rules are binding; Sources of truth (table);
  Verify before reporting; Repository layout (`lib/app`, `lib/core`, `lib/shared`,
  `lib/features`, `packages/numer_ui`, `backend/numer_identity`, `functions`, `firestore`,
  `infra`, `scripts`); Dependency rules and the boundary test; Modules (table below); How to
  add a module (registry entry, host folder, flag, base URL, account events handler, design
  mapping `DESIGN.md` 9, lazy-start test, search hook if any); Offline-first contract and which
  modules are online-only; State and data models (frozen `AppState`, the Hive typeId table,
  adapter rules); Backend and rules (server-only collections, rules tests, functions layout,
  switches such as `APPCHECK_ENFORCED`); Identity and security (`ModuleSession`, roles as
  claims, App Check status, what is never logged); Code style (the table of `DECISIONS.md`
  section F, with the comment rule and its examples); Design (`docs/DESIGN.md` is binding);
  Localization; Tests and coverage; Commits; Known debt; Agent gotchas.
- Modules table columns: module, repository, package and tag (from `pubspec.yaml`), host
  folder, flag id, needs a base URL, account events handler path in its repository (Gradus:
  none, it holds no server data). Fill it from the files, not from memory.
- Facts that changed in phase 5 and must be right: notification payloads and routes
  (P5-01a), notification categories (P5-01b), the module `search` hook (P5-03c), peer
  stats from aggregates and owner-only sessions and courses (P5-04b, P5-04c; say which is
  deployed only if `docs/numer2/STATUS.md` says so), course analysis is back (P5-07),
  the size job in CI (P5-06). If a phase 5 task was not merged, describe the code as it is.
- Keep it under 400 lines. Prefer tables and short rules to prose.
- A new check keeps docs honest: `scripts/check_doc_paths.sh` reads `AGENTS.md`,
  `README.md` and `docs/*.md` (not `docs/numer2/`), takes every backticked token that starts
  with one of `lib/ test/ packages/ functions/ firestore/ infra/ scripts/ docs/ backend/ ios/
  android/ .github/` and contains none of `< > * { } $` or a space, strips a trailing `:<line>`
  or `:<a>-<b>`, and fails listing each token that does not exist. `verify.sh` runs it.

## Steps
1. Write `scripts/check_doc_paths.sh` per Context (`set -euo pipefail`, bash, no dependency
   beyond grep and sed) and call it from `scripts/verify.sh` next to the other checks. Fix or
   remove any broken path it finds in `README.md` and `docs/*.md` that is a plain typo;
   list the others in the report.
2. Rewrite `AGENTS.md` per Context. Keep every rule the current file states unless a later
   decision changed it; when you drop or change one, name it in the report with the reason.
3. Every command in `AGENTS.md` must exist in `scripts/` or be a plain `flutter`/`dart`/`npm`
   command that runs in this repository; run each one you name (or say why not, for example a
   deploy).
4. Update `README.md`'s documentation table only if a link broke.
5. Run `./scripts/verify.sh`.

## Non-goals
- No code change outside `scripts/`. No change to rules, conventions or decisions: the file
  describes them.
- `README.md` (P6-02), `docs/PRODUCT.md` (P6-03) and `docs/INFRASTRUCTURE.md` (P6-04) are
  rewritten in their own tasks.

## Constraints
- No server address, IP, host name, secret or personal address.
- Each subject is owned by one doc; `AGENTS.md` links rather than repeats.
- English; no emoji; no long dashes as separators.
- Do not deploy, do not push, do not connect to any server.

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0 and runs `check_doc_paths.sh`.
- [ ] Every path `AGENTS.md` names exists (the new check passes).
- [ ] Every command it names was run, or the report says why not.
- [ ] `AGENTS.md` is under 400 lines and has the sections of Context in that order.
- [ ] The report lists rules dropped or changed, with reasons.

## User actions
- None.

## Deliverable
Branch `numer2/p6-01-agents-md`, one commit, message `docs: rewrite agents.md for the superapp` (subject line only). Do not push.
Report: files changed, verify output, the commands run, rules dropped or changed, broken paths found elsewhere.

## Stop and ask if
- Two sources disagree on a rule (for example `DECISIONS.md` and the current `AGENTS.md`) and no later decision settles it.
