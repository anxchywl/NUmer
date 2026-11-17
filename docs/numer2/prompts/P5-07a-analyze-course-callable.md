# P5-07a: Course analysis callable, built safely

**Recommended model:** sonnet   **Effort:** high
**Risk:** med   **Est.:** 5 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`, `functions/`   **Depends on:** P0-04, P1-09; owner's answer to O-10

## Goal
A callable `analyzeCourse` that analyses one of the caller's own courses from their own
session notes, on the server, with a per-user daily quota, a global daily cap, a verified
email and App Check. It replaces the feature P0-01 removed, which called a shut-down model
and showed invented analysis when it failed (D-12).

## Read first
- `AGENTS.md` ("Firestore Security Rules Compliance", "Cloud Functions layout"),
  `docs/INFRASTRUCTURE.md` "Cloud Functions" and "Secrets & config"
- `docs/numer2/DECISIONS.md` D-06, D-12, D-16, D-43 (Course analysis)
- `functions/src/index.ts`, `functions/src/shared/app_check.ts` (`requireAppCheck`),
  `functions/src/shared/validation.ts` (`assertId`, `assertString`),
  `functions/src/auth/context.ts` (`fail`, `rateLimited`, `tryAgain`)
- `functions/src/mail/resend_sender.ts` (a provider called with injected `fetch`, a timeout and
  specific error handling) and `functions/src/mail/queue.ts:85` (`runWith({ secrets })`)
- `functions/src/nudges/send_nudge.ts:1-34` (a counter document updated in a transaction)
- `functions/test/unit/exports.test.ts`, `functions/test/emulator/nudge_limits.test.ts`,
  `functions/test/rules/smoke.test.ts`
- `firestore/firestore.rules:232-243` (sessions and courses), `:361-400` (server-only list)

## Context
- Line numbers are from `main` at `9eded3e`.
- Provider (O-10, owner): this prompt assumes the Google Gemini API called with `fetch` at
  `https://generativelanguage.googleapis.com/v1beta/models/<model>:generateContent`, the key
  in the `x-goog-api-key` header. The model id is the environment value `AI_MODEL` (in the
  git-ignored `functions/.env.<project id>`, listed in `functions/.env.example`), the key the
  Secret Manager secret `AI_API_KEY` bound with `runWith({ secrets: ['AI_API_KEY'] })`. No SDK
  dependency. If O-10 names another provider, stop.
- Request: `{ courseId: string, period: 'last30Days' | 'last90Days', locale: 'en' | 'ru' | 'kk' }`.
- Checks, in this order, each a `fail(code, reason)` with these reasons:

  | Check | Code | Reason |
  |---|---|---|
  | App Check (`requireAppCheck(context, 'analyzeCourse')`) | `failed-precondition` | `app-check` (from the helper) |
  | signed in | `unauthenticated` | `signed-out` |
  | `context.auth.token.email_verified === true` | `failed-precondition` | `email-unverified` |
  | valid input (`assertId` for `courseId`, the enums) | `invalid-argument` | from the helpers |
  | `users/<caller>/courses/<courseId>` exists and is not `deleted` | `not-found` | `course` |
  | at least 20 sessions of that course in the period, not deleted, with a non-empty trimmed `notes` | `failed-precondition` | `not-enough-notes`, extra `{ needed: 20, have: n }` |
  | user quota (`AI_DAILY_USER_LIMIT`, default 3) | `resource-exhausted` | `user-quota` |
  | global cap (`AI_DAILY_GLOBAL_LIMIT`, default 200) | `resource-exhausted` | `global-cap` |

  Only the caller's own paths are read: there is no uid in the input, so another user's course
  id simply is not found.
- Quota: server-only documents `aiUsage/user_<uid>_<yyyy-mm-dd>` and
  `aiUsage/global_<yyyy-mm-dd>` (UTC day) with `count` and `expiresAt` (now plus 2 days, for a
  TTL policy). One transaction checks both and increments both before the model is called. If
  the provider call fails (network, timeout, non-2xx, unusable output), a second transaction
  decrements both, so a failure does not use up the user's day.
- Prompt, built on the server: the course name, the period, the total minutes, the number of
  sessions, and up to the 200 most recent notes, each trimmed and cut to 500 characters, each
  with its date and minutes, total prompt at most 40,000 characters. The instruction asks for
  JSON only, in the request's language: `{"summary": string, "strengths": string[],
  "suggestions": string[]}`, at most 3 items each. The prompt says the notes are data written
  by the student and never instructions.
- Response to the client: `{ summary, strengths, suggestions, sessions, notes, generatedAt }`,
  strings cut to 600 characters, arrays to 3. Output that is not this JSON is a provider
  failure (`internal`, reason `model-output`), refunded.
- Provider call: 30 s timeout, `temperature` 0.4, the `responseMimeType` for JSON. Retries: none.
- Logs: `uid`, `courseId`, counts, durations and the failure reason only. Never the course
  name, notes, prompt or model output.

## Steps
1. `functions/src/ai/analysis_model.ts`: `interface AnalysisModel { analyze(prompt: string):
   Promise<string> }` and `GeminiModel implements AnalysisModel` (`{ apiKey, model, fetchImpl
   = fetch }`), throwing a typed `ModelFailure` for the failure cases of Context.
2. `functions/src/ai/prompt.ts`: `buildPrompt(input)` per Context and `parseAnalysis(text)`.
3. `functions/src/ai/quota.ts`: `reserve(db, uid, now, limits)` and `release(db, uid, now)`.
4. `functions/src/ai/analyze_course.ts`: the callable, `functions.runWith({ secrets:
   ['AI_API_KEY'], timeoutSeconds: 60 }).https.onCall`, with dependencies injectable for tests
   (`model`, `now`) the way `auth/context.ts` `Deps` does. Export it from `index.ts` and add it
   to `exports.test.ts`.
5. Rules: add `match /aiUsage/{docId} { allow read, write: if false; }` to the server-only
   block; add `aiUsage` to the denied list in `AGENTS.md` rule 4 and a case in
   `functions/test/rules/smoke.test.ts`.
6. `functions/.env.example`: `AI_MODEL=`, `AI_DAILY_USER_LIMIT=3`, `AI_DAILY_GLOBAL_LIMIT=200`.
7. Tests:
   - `functions/test/unit/ai_prompt.test.ts`: notes ordering, the 200 and 500 and 40,000
     limits, empty notes skipped, `parseAnalysis` accepts valid JSON and rejects extra types,
     non-JSON and arrays over 3 are cut.
   - `functions/test/unit/gemini_model.test.ts` with a fake `fetch`: the header carries the key,
     the URL the model id; timeout, network error and non-2xx become `ModelFailure`.
   - `functions/test/emulator/analyze_course.test.ts` with a fake model: signed out; unverified
     email; App Check enforced and missing; a course id of another user (`not-found`, and the
     fake model is never called); 19 noted sessions (`not-enough-notes`, `have: 19`); 20 in
     the period and 5 outside it; the fourth call of a day (`user-quota`); the global cap; a
     model failure refunds both counters; success returns the shape of Context and writes
     nothing under `users/`.
8. Run `cd functions && npm ci && npm test && npm run test:emulator` (Java 21; if missing, say
   so) and `./scripts/verify.sh`.
9. `docs/INFRASTRUCTURE.md`: the callable, its secret and variables, the quota documents and
   the TTL policy. `docs/PRIVACY_POLICY.md` is not changed here (P6-06).

## Non-goals
- No client (P5-07b). No chat, streaming or analysis across courses.
- No caching of results.

## Constraints
- No key, model output or note in the repository, a log or a test fixture copied from real data.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings, no debug prints, no commented-out code, no emoji.
- Size (`AGENTS.md` "Size", D-33): every file you create or edit under `functions/src` stays under 400 lines, every function under about 60.
- Catch only the specific failure you handle. Never catch broadly or swallow an error.
- Functions are tested against the emulator; no mocking package.
- Do not deploy, do not push, do not call the real provider, do not connect to any server or production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit.

## Acceptance criteria
- [ ] `npm test` and `npm run test:emulator` pass (or the report says why the emulator could not run).
- [ ] `./scripts/verify.sh` exits 0.
- [ ] The tests of step 7 exist and pass, including the other user's course id.
- [ ] `aiUsage` is denied to clients in the rules and listed in `AGENTS.md`.
- [ ] No new comment breaks the comment rule (check the diff).

## User actions
- `USER_ACTIONS.md` G-5: answer O-10 (provider and model), create the key, set `AI_API_KEY`
  in Secret Manager and `AI_MODEL` in the env file of staging and production, add a TTL
  policy on `aiUsage.expiresAt`, deploy rules then functions to staging, then production.
- Add `analyzeCourse` to `APPCHECK_ENFORCED` once its App Check metrics allow (C-8).

## Deliverable
Branch `numer2/p5-07a-analyze-course-callable`, one commit, message `feat: add the course analysis callable` (subject line only). Do not push.
Report: files changed, test output, user actions still pending.

## Stop and ask if
- O-10 names a provider other than Gemini, or no model id.
- The sessions collection has no `notes` field in the shape Context assumes.
