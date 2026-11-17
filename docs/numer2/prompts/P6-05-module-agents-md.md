# P6-05a to P6-05d: Align each module repository's `AGENTS.md`

**Recommended model:** sonnet   **Effort:** low
**Risk:** low   **Est.:** 1.5 h per repository
**Repo / working dir:** one run per repository (table below) @ `main`   **Depends on:** P6-01

This prompt is run four times, once per task id. Each run touches one repository only and is
its own branch and commit.

| Task | Repository (local path) | Package | Verify |
|---|---|---|---|
| P6-05a | Gradus (`/Users/anx/gradus`) | `gradus_feature` | `./scripts/verify.sh` |
| P6-05b | Clavis (`/Users/anx/Clavis`) | `piano_room_feature` | `./scripts/verify.sh` |
| P6-05c | EventsBot (`/Users/anx/events_bot`) | `events_feature` in `flutter_events` | the commands of `.github/workflows/ci.yml` (it has no verify script) |
| P6-05d | Muto (`/Users/anx/muto`) | `muto_feature` over `muto_ui` | `./scripts/verify.sh` |

## Goal
Each module's `AGENTS.md` tells an agent that the module now runs inside NUmer, which
contracts that imposes, and stops stating things the integration made false. The repository
keeps its own layering and coverage floors.

## Read first
- This repository: `AGENTS.md`, `README.md`, `docs/*.md`, the package's public entry
  (`lib/<package>.dart` or, for EventsBot, `flutter_events/lib/app.dart` and
  `flutter_events/lib/events_host.dart`), its host session type, its account events handler
  (Clavis and Muto `backend/app/api/account_events.py`, EventsBot
  `backend/app/web/routers/account_events.py`; Gradus has none) and its Firebase identity
  adapter (`backend/app/config.py` and the resolver it selects)
- NUmer `AGENTS.md` (after P6-01: conventions, Modules table), NUmer `docs/DESIGN.md`
  sections 1 and 9, NUmer `docs/numer2/DECISIONS.md` section F and D-42
- NUmer `docs/numer2/RESEARCH.md` section 6 (the inventory of each module, written before
  the integration: many of its findings have been fixed since)

## Context
- Each `AGENTS.md` keeps its own sections and gains, where missing:
  - Host: NUmer mounts the package from a git tag; the host owns identity, theme, locale and
    navigation chrome; the package never imports the host.
  - UI: tokens and components come from `numer_ui` (git tag `numer-ui-v<version>`, changed only
    in the NUmer repository) and follow NUmer's `docs/DESIGN.md`; module colours map through
    section 9.
  - Token provider contract (D-42): `idToken({forceRefresh})` before every request, never
    stored; `onSessionExpired` once on a 401; module state keyed on the account id.
  - Production identity: the Firebase adapter (`numer_identity`) is the production path;
    other modes are for development and are refused in production. Name the setting that
    selects it, from the repository's config.
  - Account events: the handler's path, that it is idempotent on the event id, what
    `account.deleted` removes and keeps, and that `account.disabled` is recorded only (D-42).
    Gradus: says it holds no server data and has no handler.
  - Conventions: where this file is silent, the table of NUmer `DECISIONS.md` section F
    applies; copy only the rows it lacks.
- Stale claims: for every statement in this repository's `AGENTS.md`, `README.md` and
  `docs/*.md` that names a file, function, setting, route or behaviour, check it against the
  code. Use `RESEARCH.md` section 6 as a list of places to look, not as truth. Fix what is
  false; do not add new documentation beyond the points above.
- Clavis's `AGENTS.md` is 8 lines; give it headed sections like the others, keeping every
  rule it states.

## Steps
1. Edit `AGENTS.md` per Context.
2. Fix the stale claims you find in `AGENTS.md`, `README.md` and `docs/*.md`; list each with
   the old text, the reality and the file and line that proves it.
3. Check every path the edited files name exists (`test -e` on each backticked path).
4. Run the repository's verify (table above).

## Non-goals
- No code change. No change to coverage floors, layering or the repository's own rules.
- No NUmer change.

## Constraints
- No server address, IP, host name, secret or personal address.
- Commit conventions of NUmer `DECISIONS.md` section F.
- English; no emoji.
- Do not deploy, do not push, do not tag, do not connect to any server.

## Acceptance criteria
- [ ] The repository's verify passes.
- [ ] `AGENTS.md` covers each point of Context (or says it does not apply, for Gradus's handler).
- [ ] The report lists every stale claim fixed, with proof, and every path checked.

## User actions
- None.

## Deliverable
Branch `numer2/p6-05<letter>-agents-md` in that repository, one commit, message `docs: align agents.md with the numer host` (subject line only). Do not push.
Report: files changed, the stale claims table, verify output.

## Stop and ask if
- The code contradicts a NUmer decision (for example a token is stored), rather than only the docs: report it as a defect and do not change the code.
