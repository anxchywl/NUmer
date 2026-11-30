# P6-03: `docs/PRODUCT.md`

**Recommended model:** sonnet   **Effort:** medium
**Risk:** low   **Est.:** 3 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** phase 5 merged

## Goal
One document that says what the app does today, tab by tab, what needs a connection, and
who can see what. It is the source an App Review answer, a privacy policy or a new
contributor starts from.

## Read first
- `docs/PRODUCT.md` (146 lines), `docs/DESIGN.md` sections 3 and 4, `docs/APP_REVIEW.md`
- `docs/numer2/DECISIONS.md` D-20, D-21, D-26, D-27, D-42, D-43, and the open questions in
  `docs/numer2/USER_ACTIONS.md`
- `lib/app/shell/shell_tabs.dart`, `lib/app/modules/module_registry.dart`, each feature's
  barrel and main screen under `lib/features/`
- `firestore/firestore.rules` (who reads what), `functions/src/feed/`, `functions/src/roles/`
- Each module's `docs/PRODUCT.md` in `/Users/anx/{gradus,Clavis,events_bot,muto}` for what
  the module itself does

## Context
- `docs/PRODUCT.md` owns user-facing behaviour. It names no file path except where a feature
  folder helps a reader find the code (one per section heading, as today), and no command.
- Sections, in order: one paragraph on what NUmer is; Navigation (the five tabs, Settings from
  the avatar, modules as pushed screens); by tab: Home (today, Upcoming, News), Habits, Study
  (courses, timers and sessions, statistics, history and export, course analysis, GPA),
  Groups (leaderboards, member stats, nudges), Campus (events, marketplace, piano room,
  search), Settings (profile, appearance, notifications, about, delete account); Accounts and
  verification (sign-up and reset by code, deletion and what it removes in each module);
  Offline and online (a table: area, works offline, needs a connection, what the user sees
  offline); Who can see what (a table: data, owner, group co-members, operators with a module
  role, editors, nobody else; include session notes, hidden courses, aggregates, listings,
  reports, bookings, event requests); Open product questions (links to the open items in
  `DECISIONS.md` and `USER_ACTIONS.md`, no answers invented).
- Describe behaviour as the code is on `main`. Where a change is merged but not yet deployed
  or released (for example a rules change waiting for an adoption check), say "after the
  next release" and link `docs/numer2/STATUS.md`; never describe the future as present.
- Flags: a module behind a flag is described with "shown when switched on for you".

## Steps
1. Rewrite `docs/PRODUCT.md` per Context.
2. Check each "who can see what" row against `firestore/firestore.rules` and the module
   backends' role checks; cite the rule line in the report for each row.
3. Run `./scripts/verify.sh`.

## Non-goals
- No code change. No design rules (they are in `DESIGN.md`).

## Constraints
- No server address, secret or personal address.
- English; no emoji.
- Do not deploy, do not push.

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] Every tab and every registry module has a section.
- [ ] The report lists, for each "who can see what" row, the rule or backend check that backs it.

## User actions
- Read "Who can see what"; it is what the privacy policy (P6-06) will promise.

## Deliverable
Branch `numer2/p6-03-product-md`, one commit, message `docs: rewrite product.md for the superapp` (subject line only). Do not push.
Report: files changed, the rule citations, verify output.

## Stop and ask if
- The code and a module's own `docs/PRODUCT.md` disagree on who can see something.
