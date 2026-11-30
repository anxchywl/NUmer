# P6-04: `docs/INFRASTRUCTURE.md`

**Recommended model:** sonnet   **Effort:** medium
**Risk:** low   **Est.:** 3 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** phase 5 merged, P6-01

## Goal
Make `docs/INFRASTRUCTURE.md` the single home for how NUmer is built, run, deployed and
operated, organised for the finished superapp instead of the order in which phases added
sections.

## Read first
- `docs/INFRASTRUCTURE.md` (470 lines), `AGENTS.md` (after P6-01), `docs/PERFORMANCE.md`,
  `infra/RUNBOOK.md`, `infra/backup/README.md`, `infra/monitor/README.md`,
  `infra/deletion-drill/README.md` (P5-02)
- `scripts/` (every script and its header), `.github/workflows/`, `firebase.json`,
  `functions/package.json`, `functions/.env.example`
- `firestore/firestore.rules`, `firestore/firestore.indexes.json`, `functions/src/index.ts`
  and each `functions/src/<area>/`
- `docs/numer2/USER_ACTIONS.md` (deploy order and owner steps), `docs/numer2/DECISIONS.md`
  D-05 to D-08, D-23, D-37, D-42

## Context
- It owns: setup, environments (staging, production, emulators), verify and CI, run,
  release, deploy order; Firebase (data model, rules, functions by area, environment
  switches and secrets by name); module backends, identity, roles, account events; the feed;
  remote flags and module base URLs; notifications (payload format and routes); operations
  (backups, restore tests, the monitor, host hardening, the deletion drill). It links to
  `infra/*/README.md` for the details of each script rather than copying them.
- Sections, in this order: Overview (one diagram in text of app, Firebase, module backends);
  Setup; Environments; Verify and CI; Run; Release; Deploy order (functions, rules, indexes,
  module backends, as `USER_ACTIONS.md` orders them); Firebase (data model table, rules,
  functions table: name, trigger, area, secrets and switches); Module backends (table: module,
  identity mode, roles claim, account events path, what it stores); Identity; Roles; Account
  events; Feed; Flags and base URLs; Notifications; Operations; Native platforms;
  Localization tooling; Key files.
- No server detail: no address, IP, host name, port, container name or path on the host.
  Name secrets and variables, never their values.
- Every command must run in this repository as written, or be marked as an owner command
  (deploys); the executor runs every non-deploy command it writes.

## Steps
1. Rewrite `docs/INFRASTRUCTURE.md` per Context. Keep every fact the current file states
   that is still true; move a fact to another doc only if `AGENTS.md` Sources of truth gives
   that subject to it, and link it.
2. Check the functions table against `functions/src/index.ts` and the exports test, and the
   data model table against `firestore/firestore.rules`; every collection in the rules
   appears once.
3. Run every non-deploy command you wrote; record the output summary in the report.
4. Run `./scripts/verify.sh` (it runs `check_doc_paths.sh`).

## Non-goals
- No code, script or workflow change. No change to `infra/*/README.md` beyond fixing a broken link.

## Constraints
- No server address, IP, host name, port, secret value or personal address.
- English; no emoji.
- Do not deploy, do not push, do not connect to any server.

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] Every exported function and every collection in the rules appears in its table.
- [ ] The report lists each command run and its result, and each owner-only command.
- [ ] `grep -nE "[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}" docs/INFRASTRUCTURE.md` finds only loopback addresses.

## User actions
- None.

## Deliverable
Branch `numer2/p6-04-infrastructure-md`, one commit, message `docs: rewrite infrastructure.md for the superapp` (subject line only). Do not push.
Report: files changed, commands run, verify output.

## Stop and ask if
- A command in the current file no longer works and the right one is not in `scripts/` or `package.json`.
