# Account deletion drill

Two read-only checks and a checklist that show whether a deleted NUmer account left
anything behind in Firebase and in the module backends, and whether the
[account event](../../docs/INFRASTRUCTURE.md#account-events) reached each of them.

| Script | Runs | Checks |
|---|---|---|
| `functions/scripts/deletion_drill.js` | any machine with a read credential for the project | Firebase Auth, Firestore, the delivery record of the account event |
| `infra/deletion-drill/check-module.sh` | the module host | one module database, through its running container |

## What it proves

For one uid:

- Auth has no such user.
- Firestore has no user document or subcollection document, public profile, group index,
  nudge sent or received, email index entry or verification code, no group created by the
  account, and no member or aggregate document in the groups the purge recorded.
- The purge marker `deletedUsers/<uid>` says `done`.
- The account event is `delivered` to `clavis`, `events` and `muto`.
- Clavis holds no booking, booking request or weekly limit under the uid, Events and Muto
  hold no Firebase identity with it, and each of the three recorded the event.

Gradus holds no server data: its grades are Firestore documents under `users/<uid>`.

## What it does not prove

- That backups are free of the account. They age out with the module's retention: Clavis
  keeps the newest `BACKUP_KEEP` daily copies (14 in its example settings), Muto and Events
  delete local dumps after `BACKUP_RETENTION_DAYS` (14 by default). An offsite copy follows
  the retention of its storage, which this repository does not set. Restoring an older
  backup brings the account back, and a delivered event is not sent again.
- That rows keyed on a module's own user id are gone. The module checks look for the uid;
  the removal of what hangs off that user is covered by each module's tests. Check the
  screens in the app too: the test listing and its photo are gone.
- That stored images are gone. Muto deletes them after the database commit and leaves a
  failed delete to its storage reconciliation.
- Anything about data kept on purpose: past piano bookings under `deleted-account`,
  published events owned by "Removed user", Muto moderation records without the user, and a
  Telegram or password account in Events, which loses only its NUmer identity.
- Anything about Telegram's own data.
- Anything about server-only records that are outside the purge: `deletedUsers`,
  `accountEvents` and `roleAudit` keep the uid, and `authAudit`, `authRateLimits`,
  `joinAttempts`, `nudgeLimits` and `mailQueue` are written with an `expiresAt`.
- Reset codes in `authCodes`, which are keyed by the address and not by the uid.

## Requirements

- Firebase check: Node 22, `npm ci` in `functions`, and `GOOGLE_APPLICATION_CREDENTIALS`
  pointing to a credential of the project that can read Auth and Firestore. Keep the file
  outside the repository.
- Module check: Bash and `docker` on the module host, with the module's containers running.
  Postgres runs in a session that refuses writes. SQLite is opened with `mode=ro` through
  the Python of the Clavis backend container.

Neither script writes anything, and neither takes a host, port or URL.

## Arguments

Firebase check, from `functions`:

```bash
GCLOUD_PROJECT=<project id> node scripts/deletion_drill.js --uid <uid>
```

It refuses to run without `GCLOUD_PROJECT`. It first prints the project it reads and whether Firestore and Auth are `live` or an
`emulator`; check that line before trusting the rest. Then it prints `ok` or `LEFT <what>`
per check, the number of former groups it checked, then the event status and one line per
module with its delivery status, attempts and last HTTP status. Without `deletedUsers/<uid>`
the former groups are unknown, so it reports `LEFT`. The marker is meant to expire 30 days
after the request, so run it soon.

Module check:

| Argument | Default | Meaning |
|---|---|---|
| `--module <clavis\|events\|muto>` | required | which checks to run |
| `--container <name>` | required | Clavis: the backend container. Events and Muto: the database container |
| `--uid <uid>` | required | 1 to 128 letters and digits |
| `--db-path <file>` | `/data/clavis.sqlite3` | Clavis only: the database inside the container |
| `--db-user <user>` | required for Postgres | database user |
| `--db-name <name>` | required for Postgres | database name |

```bash
sudo bash <install dir>/check-module.sh --module clavis --container <clavis backend container> --uid <uid>
```

```bash
sudo bash <install dir>/check-module.sh --module events --container <events database container> --db-user <user> --db-name <database> --uid <uid>
```

```bash
sudo bash <install dir>/check-module.sh --module muto --container <muto database container> --db-user <user> --db-name <database> --uid <uid>
```

Both scripts exit 0 only when everything passed, 1 when something is left or missing or a
database cannot be read, and 2 for refused arguments.

## Checklist

Run it after all three handlers are deployed and listed in `ACCOUNT_EVENT_TARGETS`.

1. On production, sign up a test account with a test address and verify it by code. Note its
   uid.
2. Add the uid to the `allow` lists of `gradus`, `clavis`, `events` and `muto` in
   `config/app`.
3. Create data everywhere: a course, sessions and a habit; join a group and send a nudge; a
   grade in GPA; a piano booking in the future; a "Remind me" and an event request in
   Events; a listing with a photo, a favourite and a report in the marketplace. Link
   Telegram only with a throwaway Telegram account, or skip it and say so.
4. Before deleting, run the three module checks and see `LEFT` in each. This proves the
   check sees the data. `MISSING processed event` is expected here.
5. Delete the account in Settings.
6. Within 15 minutes run `deletion_drill.js` and the three module checks. Every check line
   must be `ok`, the event and the three modules `delivered`, and each script must exit 0.
7. Remove the uid from the `allow` lists.
8. Record the result in [App review](../../docs/APP_REVIEW.md#deletion-drill).

A `pending` delivery is retried every 15 minutes at first, so run the check again later. For
a `failed` or `unrouted` event, or any `LEFT` line, treat deletion as broken and do not sign
the drill off.

## Self-test

Needs only Docker. It pulls `postgres:16-alpine` and `python:3.12-slim` if they are missing.

```bash
bash infra/deletion-drill/test/run.sh
```
