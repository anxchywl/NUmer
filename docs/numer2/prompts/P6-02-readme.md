# P6-02: `README.md`

**Recommended model:** sonnet   **Effort:** low
**Risk:** low   **Est.:** 1.5 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P6-01

## Goal
A README that introduces NUmer as the campus superapp it now is and sends each reader to
the right document. Today it describes a study app with "AI insights paused" and no modules.

## Read first
- `README.md` (49 lines), `AGENTS.md` (after P6-01: Sources of truth, Modules table)
- `docs/PRODUCT.md`, `docs/INFRASTRUCTURE.md` (setup and emulator sections),
  `docs/PRIVACY_POLICY.md`, `docs/numer2/STATUS.md`
- `pubspec.yaml` (version), `lib/app/modules/module_registry.dart`

## Context
- `README.md` owns the introduction and the links. It repeats no command from
  `docs/INFRASTRUCTURE.md` except `./scripts/verify.sh`; for setup it names what is needed and
  links to the section.
- Sections, in order: title and one-line tagline; what it is (two short paragraphs: the daily
  study tools and the campus modules behind one NUmer account; offline-first; EN, RU, KK);
  download links (the two store links already in the file); modules (table: module, what it
  does in one line, status from `STATUS.md` and the flags: "in the app" or "behind a flag");
  documentation (table: every doc in the Sources of truth of `AGENTS.md`, plus
  `infra/RUNBOOK.md`, `docs/PERFORMANCE.md`, `docs/APP_REVIEW.md`); a short tree (top-level
  folders only, one line each); getting started (prerequisites: the Flutter version from CI,
  Node 22, Java 21 for the emulators; which Firebase config files a clone needs and that they
  are not in the repository; run against the emulator, linked); verify (`./scripts/verify.sh`
  and what it does not run, linked to its header); contributing (read `AGENTS.md`; one task,
  one branch, conventional commits); licence and privacy.
- Remove the badges that state facts that can go stale (user count, Dart version) unless a
  source in the repository backs them. Keep the platform badge only if macOS is still a
  supported target (check `macos/` and `docs/INFRASTRUCTURE.md`).
- Under 120 lines.

## Steps
1. Rewrite `README.md` per Context.
2. Run `./scripts/verify.sh` (it includes `check_doc_paths.sh` from P6-01).

## Non-goals
- No change to other docs.

## Constraints
- No server address, secret or personal address. The support address and privacy URL are
  public (`docs/numer2/USER_ACTIONS.md` E-2) and may be linked.
- English; no emoji.
- Do not deploy, do not push.

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] No command other than `./scripts/verify.sh` is repeated from `docs/INFRASTRUCTURE.md`.
- [ ] Every module in the registry is in the table; every doc of Sources of truth is linked.

## User actions
- None.

## Deliverable
Branch `numer2/p6-02-readme`, one commit, message `docs: rewrite the readme for the superapp` (subject line only). Do not push.
Report: files changed, verify output.

## Stop and ask if
- A store link or the licence line needs a fact only the owner has.
