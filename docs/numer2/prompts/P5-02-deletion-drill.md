# P5-02: Deletion fan-out drill, end to end

**Recommended model:** sonnet   **Effort:** medium
**Risk:** med   **Est.:** 4 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P4-07, P4-18, P4-19

## Goal
Give the owner read-only tools and a checklist that prove a deleted NUmer account leaves
nothing behind in Firebase and in the three module backends, and that every account event
was delivered. App Store guideline 5.1.1(v) asks for this, and nothing checks it end to end
today.

## Read first
- `AGENTS.md`, `docs/INFRASTRUCTURE.md` sections "Account events" and "Operations"
- `docs/numer2/DECISIONS.md` D-08, D-17, D-42 (`account.disabled`, Events deletion)
- `docs/numer2/USER_ACTIONS.md` C-6, F-3, G-1; `docs/APP_REVIEW.md`
- `functions/src/account/purge_user.ts` (what is deleted, and `recordEvent` at lines 87-101),
  `functions/src/account/event_delivery.ts:13-25, 95-135` (delivery records and statuses),
  `functions/src/shared/user_writes.ts:5` (`deletedUsers/{uid}`), `functions/scripts/set_roles.js`
  (the script pattern: `parseArgs`, `--dry-run`, `GOOGLE_APPLICATION_CREDENTIALS`)
- `firestore/firestore.rules:205-330` (every collection under `users/{uid}`)
- `infra/backup/restore-test.sh`, `infra/backup/README.md`, `infra/backup/test/run.sh`
  (argument style, no host or URL, self-test against throwaway containers)
- Module handlers, to learn what each one keys on:
  `/Users/anx/Clavis/backend/app/infrastructure/store/sqlite.py:17-48, 160-185`,
  `/Users/anx/events_bot/backend/app/services/account_deletion.py`,
  `/Users/anx/events_bot/backend/app/models/identity.py`,
  `/Users/anx/muto/backend/app/application/account_deletion.py`,
  `/Users/anx/muto/backend/app/infrastructure/db/models/user.py`

## Context
- Line numbers are from `main` at `9eded3e` and the module repos' `main`.
- The event for a deletion is `accountEvents/deleted_<uid>` with `type`, `issuer`
  (`https://securetoken.google.com/<project id>`), `subject` (the uid), `status` (`pending`,
  `delivered`, `failed`, `unrouted`) and `deliveries.<module>.{status, attempts,
  lastAttemptAt, lastHttpStatus}` for `clavis`, `events`, `muto`. `deletedUsers/<uid>` keeps
  `status` (`done` when the purge finished) and `groupIds`, the groups the user owned or was in.
- What must be gone after a deletion, by place:

  | Place | Check, all read-only |
  |---|---|
  | Firebase Auth | `getUser(uid)` fails with `auth/user-not-found` |
  | Firestore | no `users/<uid>` document and no document in any of its subcollections (`listCollections()`), no `publicProfiles/<uid>`, `groupIndex/<uid>`, no `nudges` with `senderId` or `receiverId` equal to the uid, no `email_index` document with that `uid`, no `authCodes/verify_<uid>`, and for each id in `deletedUsers/<uid>.groupIds` no `groups/<id>/members/<uid>` or `groups/<id>/aggregates/<uid>`, and no group with `createdBy` equal to the uid |
  | Gradus | holds no server data (its grades are `users/<uid>/courseGrades` and `semesters`, covered above) |
  | Clavis (SQLite) | no row in `bookings`, `booking_requests` or `weekly_limits` with `subject` = uid; `processed_account_events` has `deleted_<uid>`. Past bookings are kept under the subject `deleted-account` by design |
  | Events (Postgres) | no row in `user_identities` with `provider_subject` = uid; `processed_account_events` has `deleted_<uid>`. Published events stay, owned by the "Removed user" row (D-42) |
  | Muto (Postgres) | no row in `user_identities` with `provider_subject` = uid; `processed_account_events` has `deleted_<uid>` |

- The module checks run on the host where the modules run, inside each module's running
  database or backend container, which the owner names on the command line. The scripts take
  no host, address or port and contain none. Postgres checks run with
  `PGOPTIONS='-c default_transaction_read_only=on'`; the SQLite check opens the file with
  `mode=ro` through Python's `sqlite3` inside the Clavis backend container (the image has
  Python, `infra/backup/README.md`).
- A uid is 1 to 128 characters of `[A-Za-z0-9]`; the scripts refuse anything else before
  building a query, and pass the value as a bound parameter (`psql -v uid=...` with
  `:'uid'`, Python `?`).

## Steps
1. `functions/scripts/deletion_drill.js --uid <uid>`: performs the Auth and Firestore checks
   of Context with the Admin SDK and prints one line per check, `ok` or `LEFT <what>`, then
   the account event: overall `status` and one line per module with its delivery status,
   attempts and last HTTP status. Exit 0 only when every check is `ok` and every listed
   module is `delivered`. It writes nothing. Usage line and the credentials note as in
   `set_roles.js`.
2. `infra/deletion-drill/check-module.sh --module <clavis|events|muto> --container <name>
   --uid <uid> [--db-path <file>] [--db-user <user>] [--db-name <name>]`: runs the module's
   checks of Context with `docker exec` in the named container (`--db-path` for Clavis,
   default `/data/clavis.sqlite3` as in Clavis `backend/app/config.py:125`; `--db-user` and
   `--db-name` for Postgres, required) and prints `ok` or `LEFT <table>: <count>` per table and
   `ok` or `MISSING processed event`. Exit 0 only when all are `ok`. `set -euo pipefail`,
   shellcheck clean.
3. `infra/deletion-drill/test/run.sh`: like `infra/backup/test/run.sh`, starts a throwaway
   `postgres:16-alpine` and a `python:3.12-slim` container, creates the minimal tables of
   Context, and asserts: a clean uid passes; a leftover row in each table fails with its name;
   a missing processed event fails; a uid with a quote or a space is refused before any
   `docker exec`; a write attempted through the Postgres session fails (prove read-only).
   Add the script to the `infra` job of `.github/workflows/ci.yml` next to the other two.
4. `infra/deletion-drill/README.md`: what the drill proves and does not (it does not prove
   that backups are free of the account; they age out with the backup retention, say how
   long from `infra/backup/README.md` or the runbook), requirements, arguments, and the
   checklist:
   1. on production, sign up a test account with a test address and verify it by code;
   2. add its uid to the `allow` lists of `gradus`, `clavis`, `events`, `muto` in
      `config/app`;
   3. create data everywhere: a course, sessions and a habit; join a group and send a
      nudge; a grade in GPA; a piano booking; a "Remind me" and an event request in Events;
      a listing with a photo, a favourite and a report in the marketplace; link Telegram only
      with a throwaway Telegram account, or skip it and say so;
   4. before deleting, run the module checks once and see `LEFT` in each (proves the check
      sees the data);
   5. delete the account in Settings;
   6. within 15 minutes run `deletion_drill.js` and the three module checks; every line `ok`;
   7. remove the uid from the `allow` lists;
   8. record the result in `docs/APP_REVIEW.md`.
5. `docs/APP_REVIEW.md`: add a section "Deletion drill" after "Moderation duty" with a
   table the owner fills (date, environment, app version, one row per place of Context with
   result) and a link to the README. Link the README from `docs/INFRASTRUCTURE.md`
   "Operations".
6. Run `./scripts/verify.sh`, `shellcheck infra/deletion-drill/*.sh infra/deletion-drill/test/run.sh`
   and `bash infra/deletion-drill/test/run.sh`. If the sandbox has no Docker, say so in the
   report and give the shellcheck output; the orchestrator runs the self-test.
7. Run `deletion_drill.js` against the Firestore and Auth emulators: start them with
   `scripts/start_emulators.sh` (or `firebase emulators:start --only auth,firestore`), create a
   user and a `users/<uid>/sessions` document with the Admin SDK, and show that the script
   reports `LEFT`; delete them and show `ok` lines and a missing account event. Paste both
   outputs. If emulators cannot start in the sandbox, say so.

## Non-goals
- No change to deletion itself, the handlers or the delivery code.
- No automated run in production and no scheduled drill.
- No check of backup files or of Telegram's own data.

## Constraints
- Every script is read-only: no Firestore write, no Auth change, no SQL other than `SELECT`.
- No server address, host name, port or container name in any committed file; container
  names are arguments.
- No secret, password or personal address in the repository.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No debug prints, no commented-out code, no emoji.
- Do not deploy, do not push, do not connect to any server or production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit.

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0; shellcheck reports nothing.
- [ ] `bash infra/deletion-drill/test/run.sh` passes, or the report says Docker was missing.
- [ ] The emulator outputs of step 7 are in the report.
- [ ] `docs/APP_REVIEW.md` has the "Deletion drill" section; the README has the checklist.
- [ ] No new comment breaks the comment rule (check the diff).

## User actions
- `USER_ACTIONS.md` G-1: run the checklist on production with a test account, after F-3
  (all three handlers deployed and listed in `ACCOUNT_EVENT_TARGETS`), and fill the table in
  `docs/APP_REVIEW.md`.

## Deliverable
Branch `numer2/p5-02-deletion-drill`, one commit, message `feat: add the account deletion drill` (subject line only). Do not push.
Report: files changed, verify and self-test output, the emulator outputs, user actions still pending.

## Stop and ask if
- A module keeps user data in a table that its deletion handler does not touch (report the table; do not add it to the check silently).
- A module keys its users on something other than the Firebase uid.
