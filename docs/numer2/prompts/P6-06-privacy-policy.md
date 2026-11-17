# P6-06: Privacy policy draft for the superapp

**Recommended model:** sonnet   **Effort:** low
**Risk:** med   **Est.:** 2 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** phase 4, P6-03. P5-07a is deferred (O-10): describe AI analysis as paused, with no data sent to any model

## Goal
A draft of `docs/PRIVACY_POLICY.md` that tells users what each part of NUmer, including the
four campus modules, stores, where, who sees it, which outside providers process it, and how
deleting the account reaches every module. The owner reviews and publishes it; the
executor only drafts.

## Read first
- `docs/PRIVACY_POLICY.md` (102 lines, effective 2025.12.25), `docs/PRODUCT.md` (after
  P6-03: "Who can see what", "Offline and online"), `docs/APP_REVIEW.md`
- `docs/numer2/DECISIONS.md` D-08, D-17, D-19, D-21, D-22, D-27, D-42, D-43, and section G
  (O-2 email provider, O-7 crash reports, O-10 AI provider)
- `docs/numer2/USER_ACTIONS.md` E-2 (support address and the published URL on `gh-pages`)
- What each module stores: Clavis `backend/app/infrastructure/store/sqlite.py:17-45`;
  EventsBot `backend/app/models/` (users, identities, events, Telegram links) and
  `backend/app/services/account_deletion.py`; Muto
  `backend/app/infrastructure/db/models/` and `backend/app/application/account_deletion.py`
  (listings, images in S3-compatible storage, reports, blocks, favourites); Gradus
  `backend/` (no stored data; syllabus files sent to its model for extraction) and NUmer
  `users/<uid>/courseGrades`, `semesters`
- NUmer `functions/src/ai/` (P5-07a: what is sent to the model and what is kept),
  `functions/src/mail/` (email provider), `lib/core/upcoming/` (device-only items),
  `lib/core/observability/` (crash reports)

## Context
- Keep the file's numbered structure and plain style. Change the effective date to the
  placeholder `<effective date, owner fills>`.
- Must cover, each in plain sentences:
  - per module (GPA, Events, Marketplace, Piano room): what it stores, where (NUmer's
    Firebase project or the module's own server), who can see it (from `PRODUCT.md`), how long;
  - the email provider for sign-up and reset codes (Resend, O-2) and what it receives;
  - push tokens (Firebase Cloud Messaging) and the notification categories the user can switch off in Settings (P5-01b);
  - crash reports (Crashlytics, O-7), as today;
  - course analysis: what is sent to the AI provider (the course name, session dates,
    minutes and notes of the chosen period), that nothing is stored by NUmer beyond daily
    usage counters, and the provider by name from O-10; if O-10 is unanswered write
    `<AI provider, owner fills>`; if P5-07 is not merged, keep the current "unavailable" text;
  - Telegram, only for users who link it in Events: what is linked and that unlinking or
    deleting removes the NUmer link;
  - marketplace user content: listings and photos are visible to signed-in students,
    reports go to operators, community rules apply;
  - deletion: deleting the account in Settings removes NUmer data and sends a deletion
    event to each module, which deletes or anonymises its data within 72 hours of delivery
    retries; what is kept (published events credited to "Removed user", past piano bookings
    without the account, backups until they age out) and for how long (from
    `infra/backup/README.md` or the runbook; if no retention is written down, a placeholder for
    the owner);
  - device-only data (Upcoming items, notification schedules, drafts);
  - contact: the support address of E-2.
- Never promise more than the code does. Each sentence that states a behaviour has a source
  file in the report.

## Steps
1. Rewrite `docs/PRIVACY_POLICY.md` per Context.
2. In the report, a table: each statement, the file and line that backs it, or "owner fills".
3. Run `./scripts/verify.sh`.

## Non-goals
- No publishing: do not touch the `gh-pages` branch.
- No legal advice and no jurisdiction-specific clauses beyond the current file's.

## Constraints
- Placeholders stay as written; no invented dates, retention periods or provider names.
- No server address, secret or personal data other than the public support address.
- English; no emoji.
- Do not deploy, do not push.

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] Every point of Context is covered or carries an owner placeholder.
- [ ] The report's statement table has a source for every behaviour.

## User actions
- `USER_ACTIONS.md` G-3: read the draft, fill the placeholders, approve it, regenerate the
  `gh-pages` page from it and update the store listings' privacy answers if the data types
  changed.

## Deliverable
Branch `numer2/p6-06-privacy-policy`, one commit, message `docs: draft the privacy policy for the superapp` (subject line only). Do not push.
Report: files changed, the statement table, the placeholders left for the owner, verify output.

## Stop and ask if
- A module stores personal data its deletion handler does not remove (report it; do not write around it).
