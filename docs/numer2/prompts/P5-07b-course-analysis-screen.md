# P5-07b: Course analysis screen

**Recommended model:** sonnet   **Effort:** high
**Risk:** med   **Est.:** 4 h
**Repo / working dir:** NUmer (`anxchywl/NUmer`) @ `main`   **Depends on:** P5-07a, P3-06

## Goal
Bring back course analysis in the app: the user picks one of their courses and a period,
asks for an analysis, and sees what the server returned, or a plain message saying why it
could not run. No sample analysis, ever (D-12).

## Read first
- `AGENTS.md`, `docs/DESIGN.md` sections 3.3, 5.3 to 5.5, 5.7, 6, 8 and 12
- `docs/numer2/DECISIONS.md` D-12, D-31, D-43 (Course analysis)
- `lib/features/ai_analysis/` (the coming-soon screen, 25 lines) and
  `test/features/ai_analysis/ai_analysis_screen_test.dart`
- `lib/features/study/study_screen.dart:88-118` (the "Course analysis" row with
  `NumerStatusLabel(l10n.comingSoon)`) and `test/features/study/study_screen_test.dart`
- `lib/features/auth/data/auth_code_api.dart:95-160` (a callable wrapper with injected call and
  error mapping by `details.reason`)
- P5-07a: `functions/src/ai/analyze_course.ts` (request, response, failure reasons)
- `lib/shared/widgets/app_toast.dart`, `packages/numer_ui/lib/src/components/numer_sheet.dart`

## Context
- Line numbers are from `main` at `9eded3e`.
- Screen (pushed, `AppBar` title `courseAnalysis`, scrollable body):

  ```
  Block
    Row  Course     value: <course name>, chevron  -> sheet with the user's courses
  SegmentedButton  Last 30 days | Last 90 days
  FilledButton     Analyze     (full width, NumerButtonChild loading while the call runs)
  -- after a result --
  Section "Summary"        body text
  Section "What went well" rows of body text (no chevron)
  Section "What to try"    rows of body text
  meta: "Based on {notes} notes from {sessions} sessions"
  ```

  The course list comes from `AppState.courses` (local data, deleted ones left out); the first
  course is preselected. The result stays on screen until the course or period changes.
  Nothing is stored on the device.
- Failures by `FirebaseFunctionsException.details['reason']`, each shown as one `body`
  sentence in place of the result, with no retry button for the first four:

  | Reason | Message key |
  |---|---|
  | `not-enough-notes` | `analysisNeedsNotes` (with `needed` and `have`) |
  | `user-quota` | `analysisUserQuota` |
  | `global-cap` | `analysisBusy` |
  | `email-unverified` | `analysisVerifyEmail` |
  | `app-check`, `model-output`, `course`, any other, `unavailable` or a network error | `analysisFailed` with a "Try again" text button |

- No sparkle icon, gradient, "AI" badge or special colour (D-12, D-31). The row on Study keeps
  its title and loses the status label; it gains a chevron.
- Strings (`{needed}`, `{have}`, `{notes}`, `{sessions}` are `int` placeholders):

  | Key | EN | RU | KK |
  |---|---|---|---|
  | `analysisCourse` | Course | Курс | Курс |
  | `analysisLast30Days` | Last 30 days | 30 дней | Соңғы 30 күн |
  | `analysisLast90Days` | Last 90 days | 90 дней | Соңғы 90 күн |
  | `analysisRun` | Analyze | Анализировать | Талдау |
  | `analysisSummary` | Summary | Итог | Қорытынды |
  | `analysisStrengths` | What went well | Что получилось | Не жақсы болды |
  | `analysisSuggestions` | What to try | Что попробовать | Не істеп көруге болады |
  | `analysisBasis` | Based on {notes} notes from {sessions} sessions | По {notes} заметкам из {sessions} сессий | {sessions} сессиядағы {notes} жазба бойынша |
  | `analysisNeedsNotes` | Add notes to at least {needed} sessions of this course in this period. You have {have}. | Добавьте заметки хотя бы к {needed} сессиям этого курса за этот период. Сейчас их {have}. | Осы кезеңде осы курстың кемінде {needed} сессиясына жазба қосыңыз. Қазір {have}. |
  | `analysisUserQuota` | You have used today's analyses. Try again tomorrow. | Вы использовали анализы на сегодня. Попробуйте завтра. | Бүгінгі талдаулар таусылды. Ертең қайталап көріңіз. |
  | `analysisBusy` | Analysis is busy today. Try again tomorrow. | Анализ сегодня перегружен. Попробуйте завтра. | Бүгін талдау бос емес. Ертең қайталап көріңіз. |
  | `analysisVerifyEmail` | Verify your email to use analysis. | Подтвердите почту, чтобы пользоваться анализом. | Талдауды пайдалану үшін поштаңызды растаңыз. |
  | `analysisFailed` | Could not analyze this course. | Не удалось проанализировать курс. | Курсты талдау мүмкін болмады. |
  | `analysisTryAgain` | Try again | Попробовать снова | Қайталау |

  Remove `aiAnalysisComingSoon` from the three ARB files; keep `courseAnalysis`; remove
  `comingSoon` only if nothing else uses it.

## Steps
1. `lib/features/ai_analysis/course_analysis_api.dart`: `class CourseAnalysisApi {
   CourseAnalysisApi({Future<Object?> Function(Map<String, Object?> input)? call}); Future<
   CourseAnalysis> analyze({required String courseId, required AnalysisPeriod period, required
   String locale}); }` with the default call through
   `FirebaseFunctions.instance.httpsCallable('analyzeCourse')`; a typed `CourseAnalysis` and an
   `AnalysisFailure` carrying the reason and the extras.
2. `lib/features/ai_analysis/course_analysis_screen.dart` per Context (split the result and
   the failure views into `course_analysis_result.dart` if the file passes about 250 lines);
   the course picker sheet through `showNumerSheet`. Delete `ai_analysis_screen.dart` and its
   test; export the new screen from the barrel.
3. Study row: drop the status label, add `showChevron: true`, open the new screen.
4. Strings per Context; `flutter gen-l10n`.
5. Tests (`test/features/ai_analysis/`), with a fake `call`:
   - success shows summary, both lists and the basis line; the request carries the course
     id, the period and the locale;
   - the button shows the loading state while the call runs and is disabled;
   - each failure reason shows its message; `not-enough-notes` shows the numbers; a network
     error shows `analysisFailed` and "Try again" calls again;
   - changing the course clears the result;
   - no course: the screen is not reachable (the Study row is hidden without courses, as
     today; keep `study_screen_test.dart` covering it).
6. Run `./scripts/verify.sh`.
7. Screenshots against the functions emulator with a fake model, or the staging callable
   once P5-07a is deployed there (say which): the empty form, loading, a result, each failure;
   light and dark, EN and RU; one at text scale 1.3.

## Non-goals
- No analysis history or cache. No chat. No change to the callable.

## Constraints
- Offline-first contract: UI never writes Firestore. The callable reads server data; offline shows `analysisFailed`.
- Every user-facing string goes in `lib/l10n/app_en.arb`, `app_ru.arb` and `app_kk.arb`, following the copy rules in `docs/DESIGN.md` section 8. Run `flutter gen-l10n`; never hand-edit `lib/l10n/app_localizations*.dart`.
- Import a feature only through its barrel. Direction is `features -> core -> shared`.
- Tests use `flutter_test` and hand-written fakes. No mocking package.
- UI: only the tokens and components of `docs/DESIGN.md`. No new colour, radius, text style, icon package or font.
- Code conventions from `AGENTS.md`. Comments only for a non-obvious *why*: lowercase, no trailing punctuation, one line. No docstrings, no debug prints, no commented-out code, no emoji.
- Size (`AGENTS.md` "Size", D-33): every file you create or edit under `lib/` stays under 400 lines, every function under about 60.
- Catch only the specific failure you handle (`FirebaseFunctionsException`). Never catch broadly.
- Do not deploy, do not push, do not connect to any production project.
- If this change makes `AGENTS.md`, `README.md` or `docs/*` wrong, fix them in the same commit (`docs/PRODUCT.md` "AI insights", `AGENTS.md` feature list: `ai_analysis` is no longer paused).

## Acceptance criteria
- [ ] `./scripts/verify.sh` exits 0.
- [ ] The tests of step 5 exist and pass.
- [ ] `grep -rn "aiAnalysisComingSoon\|auto_awesome" lib` returns nothing.
- [ ] Screenshots of step 7 are attached, and the report answers each review item of `DESIGN.md` section 11 with yes or no.
- [ ] No new comment breaks the comment rule (check the diff).

## User actions
- Release only after P5-07a is deployed to production with its key (G-5), and the privacy
  policy names the provider (P6-06, G-3).

## Deliverable
Branch `numer2/p5-07b-course-analysis-screen`, one commit, message `feat: bring back course analysis` (subject line only). Do not push.
Report: files changed, test output, screenshots, the section 11 answers, user actions still pending.

## Stop and ask if
- The callable's response or failure reasons differ from Context.
- `SegmentedButton` with two segments does not fit at text scale 1.3 in KK.
