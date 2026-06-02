# P5-06: Size budget and lazy start enforced in CI

**Recommended model:** sonnet   **Effort:** medium
**Risk:** low   **Est.:** 3 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P0-14

## Goal
A pull request that makes the Android download bigger than the recorded baseline plus the
budget fails CI, and so does a module without a lazy-start test. Today the size is measured
by hand when someone remembers (several mount tasks still owe their numbers), and
`docs/PERFORMANCE.md` says "not measured".

## Read first
- `AGENTS.md`, `docs/PERFORMANCE.md`, `docs/DESIGN.md` section 10
- `docs/numer2/DECISIONS.md` D-32 (budgets), D-42 (Events size, accepted at 1.55 MB)
- `scripts/measure_size.sh`, `scripts/verify.sh` (header: what it does not run)
- `.github/workflows/ci.yml`
- `android/app/build.gradle.kts:42-62` (release signing from `key.properties`)
- `lib/app/modules/module_registry.dart`, `test/features/*/*_lazy_start_test.dart`

## Context
- Line numbers are from `main` at `9eded3e`.
- `measure_size.sh` builds `flutter build apk --release --target-platform android-arm64
  --analyze-size` and prints `apkDownloadBytes=<n>`. A release build needs `key.properties`;
  CI has none, and the size does not depend on the signing key. A Gradle property
  `numerDebugSigning` (set in CI as `ORG_GRADLE_PROJECT_numerDebugSigning=true`) makes the
  release build type use the debug signing config; without the property nothing changes, so a
  real release can never be debug-signed by accident.
- Budget rule for CI (D-32): fail when `apkDownloadBytes` exceeds the number in
  `scripts/size_baseline.txt` by more than 1,048,576 bytes (1.0 MB). A change that is meant to
  grow the app raises the baseline in the same pull request, with the reason in the commit;
  the reviewer sees it in the diff.
- The baseline file holds one line: `<bytes> <yyyy-mm-dd> <app version>`. It is measured in
  CI (Ubuntu, Flutter 3.38.5), not on a laptop, because the numbers differ.
- Startup time stays a manual measurement on the reference device (`measure_startup.sh`,
  Samsung Galaxy S23, O-8); CI does not run it.
- Lazy start (`DESIGN.md` 10): every module in `moduleRegistry` must have
  `test/features/<id>/<id>_lazy_start_test.dart`. The tests already run in `flutter test`
  inside `verify.sh`; what is missing is a check that a new module cannot ship without one.

## Steps
1. `android/app/build.gradle.kts`: in `buildTypes.release`, use
   `signingConfigs.getByName("debug")` when `project.findProperty("numerDebugSigning") ==
   "true"`, else the release config as today.
2. `scripts/check_size_budget.sh`: runs `scripts/measure_size.sh`, reads the baseline,
   prints `apkDownloadBytes`, the baseline, the difference and the budget, and exits 1 when
   over budget or when the baseline file is missing or malformed. Also `--record` that
   rewrites the baseline with today's date and the version from `pubspec.yaml`.
3. `.github/workflows/ci.yml`: a job `size` on `ubuntu-latest` with the same pinned
   checkout and Flutter actions as `flutter`, `actions/setup-java` (temurin 17, pinned by SHA
   like the others), `node` 22, env `ORG_GRADLE_PROJECT_numerDebugSigning: true`, running
   `./scripts/check_size_budget.sh`. Pin any new action by full commit SHA with the version in
   a comment.
4. `scripts/size_baseline.txt`: create it with the line `0 0000-00-00 unmeasured` and make the
   check script treat `0` as "not recorded yet": print the size, then exit 1 with the message
   to run `--record` in CI and commit the result. (The orchestrator records the first real
   number from the CI log in a follow-up commit.)
5. `test/app/modules/lazy_start_coverage_test.dart`: for every descriptor in
   `moduleRegistry`, the file `test/features/<id>/<id>_lazy_start_test.dart` exists.
6. `docs/PERFORMANCE.md`: the size row of "Budgets" says CI enforces it with the script; the
   Baseline table points to `scripts/size_baseline.txt` for size and keeps the startup row for
   the manual measurement; add how to raise the baseline. `docs/INFRASTRUCTURE.md` "CI": the
   new job. `scripts/verify.sh` header: add that it does not run the size check.
7. Run `./scripts/verify.sh` and `bash -n scripts/check_size_budget.sh`; shellcheck it if
   available. Run `scripts/check_size_budget.sh` locally only if the sandbox has the Android
   SDK; otherwise say so.

## Non-goals
- No startup-time check in CI. No frame-time check.
- No change to `measure_size.sh` output format (other reports parse it).
- No size reduction work.

## Constraints
- No signing key, keystore or password in the repository or the workflow.
- Every new action in the workflow pinned by commit SHA.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No debug prints, no commented-out code, no emoji.
- Do not deploy, do not push, do not connect to any server or production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit.

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0 and includes the new test.
- [ ] Without `numerDebugSigning`, the release build type is byte-for-byte the same in `build.gradle.kts` behaviour (state how you checked).
- [ ] The `size` job is in `ci.yml` with pinned actions.
- [ ] `check_size_budget.sh` exits 1 for a missing, a `0` and an over-budget baseline (show a dry run with a stubbed `measure_size.sh` output, for example by an env var that points to a fake script used only by its test).
- [ ] No new comment breaks the comment rule (check the diff).

## User actions
- In GitHub, branch protection on `main`: mark `flutter`, `size`, `functions-emulator` and
  `infra` as required checks.
- After the first CI run, commit the recorded baseline (or ask the orchestrator to).

## Deliverable
Branch `numer2/p5-06-budgets-in-ci`, one commit, message `chore: enforce the download size budget in ci` (subject line only). Do not push.
Report: files changed, verify output, the dry runs, user actions still pending.

## Stop and ask if
- The release build cannot be made with the debug signing config through a Gradle property.
- `flutter build apk --analyze-size` does not run on `ubuntu-latest` with the pinned Flutter.
