# Study Planner

An offline-first Flutter study planning and productivity app for Android. Study Planner helps students organize subjects, plan weekly timetables, schedule study sessions, manage assignments and exams, keep notes, and understand their study progress.

> **Project status:** M2 through M10 are implemented and verified by GitHub Actions. M11 UI polish, accessibility and Android release packaging are implemented; CI analysis, all 38 tests and the release APK build passed in run #43. M11 remains open for owner-provided permanent application ID and production signing configuration. Physical-device airplane-mode verification passed on 2026-12-04. Local Flutter/Dart SDK is unavailable in the current execution environment, so CI is the verification environment.

## Project Overview

- **Project:** Study Planner
- **Platform:** Android (Flutter)
- **Primary mode:** Offline-first; no registration or backend required for core use
- **Local persistence:** SQLite with Drift
- **Architecture:** Follow the Stacked architecture and conventions of [edge_market_flutter](https://github.com/ShaheenDevs/edge_market_flutter), adapted to this app's offline domain
- **Optional future backend:** Node.js / Express / Sequelize / SQL, only if cloud sync or collaboration is approved and implemented
- **Reference UI:** Supplied Study Schedule mobile UI reference (pastel blue, lavender, white and mint palette; glassmorphism; rounded cards; soft gradients; animated 3D-style SVG illustrations)

## Design Direction

The visual redesign must adapt to the Study Planner features and must not add, remove, or change existing product functionality.

- Soft pastel blue, lavender, white and subtle mint gradients.
- Glassmorphism backgrounds and translucent surfaces with restrained blur and soft shadows.
- Rounded cards, pill-shaped actions, clear typography and comfortable spacing.
- Animated 3D-style SVG illustrations/icons where practical, using lightweight motion and keeping controls accessible.
- Consistent layouts across dashboard, timetable, subjects, tasks, exams, calendar, notes, progress and settings.
- Maintain legible contrast, responsive layouts and smooth performance on supported Android devices.

The reference is a visual guide, not a requirement to copy unrelated screens or features.

## Reference Repositories

- Flutter: [ShaheenDevs/edge_market_flutter](https://github.com/ShaheenDevs/edge_market_flutter)
- Node.js: [ShaheenDevs/edge_market_node_js](https://github.com/ShaheenDevs/edge_market_node_js)

### Inspected Flutter conventions

- Stacked: `StackedView`, `BaseViewModel`, and separation of View and ViewModel.
- Dependency resolution through `locator<T>()`.
- Routes and service registrations declared through `@StackedApp` and generated files.
- Feature services, model classes, reusable common helpers/widgets, and centralized app setup.
- Existing reference dependencies include Flutter, Stacked, stacked_services, build_runner and stacked_generator.

### Inspected backend conventions

- Node.js with Express and CommonJS.
- Sequelize ORM and SQL database configuration through environment variables.
- Main route module mounts feature route modules.
- Backend reference is architectural guidance only; no backend is required for the initial offline-only Study Planner release.

> The references have been inspected at the README, dependency/configuration and representative application entry/view/service files level. Further file-level inspection will be performed if/when a Study Planner backend becomes necessary.

## Features and Status

Legend: `☒` completed and tested · `[~]` implemented, testing incomplete · `☐` pending · `[!]` blocked / decision required.

### Core Features

- [x] Subject management: offline subject list with create, edit and archive actions; repository CRUD tests and dashboard widget test passed in CI run #15.
- [x] Weekly study timetable: weekday selector, recurring subject periods linked to subjects, create/edit/remove workflows, chronological ordering and overlap/time validation; verified by CI run #19.
- [x] Study session scheduling and tracking: plan subject-linked or general sessions, start/complete/cancel workflows and actual-duration tracking; verified by CI run #22.
- [x] Assignment and task management: offline task creation, editing, completion/reopening, deletion, due dates, optional subject links and low/normal/high priorities; verified by CI run #25.
- [x] Exam scheduling and countdowns: local create/edit/delete, optional subject links, date/time and countdown display; verified by CI run #29.
- [x] Study reminders and local notifications: task/exam-linked local scheduling, notification permission handling and daily/weekly repeats; verified by CI run #32.
- [x] Task priority management: low/normal/high priorities are available in task creation and editing; verified by CI run #25.
- [x] Subject-wise and general study notes: local create/edit/delete and optional subject links; verified by CI run #32.
- [x] Calendar view: date selection and daily agenda for exams, task due dates and study sessions; verified by CI run #29.
- [x] Study streak tracking: current and longest consecutive-day streaks are calculated from completed study activity; verified by CI run #34.
- [x] Study progress tracking: today, weekly and lifetime study minutes/session totals are displayed; verified by CI run #34.
- [x] Daily and weekly study activity overview: seven-day activity chart and daily/weekly metrics are displayed; verified by CI run #34.

### Free and Premium Scope

**Free**
- Core subject management.
- Weekly timetable.
- Study sessions.
- Tasks and assignments.
- Exam countdown.
- Study reminders.
- Local notes.
- Basic calendar.
- Local streaks and progress tracking.

**Premium (future scope; not part of initial core implementation)**
- Advanced study analytics and reports.
- Multiple study plans and timetable configurations.
- Shared schedules and collaboration.
- Cloud backup and synchronization.
- Home screen widgets.
- Premium themes and customization.

Premium functionality must remain clearly separated from the free offline core. No subscription or payment integration is planned until separately approved.

## Technical Architecture

### Flutter application

Follow the reference's Stacked architecture and adapt only where required for offline-first data access:

- Views: screen layout and UI composition.
- ViewModels: presentation state and user actions.
- Services/repositories: feature operations and persistence coordination.
- Models: typed domain entities and data transfer/mapping objects.
- Local database: Drift over SQLite, with schema versioning and migrations.
- Common UI: reusable glass surfaces, cards, buttons, typography, spacing and animation components.
- Navigation and dependency injection: Stacked routes and service locator, generated using the configured Stacked tooling.

Do not introduce a competing state-management architecture without discussing it first.

### Offline-first principles

- All essential features must work without internet.
- Do not require registration, remote authentication, Firebase or Supabase for core use.
- Persist user-created content locally.
- Keep data access behind repositories/services so future export, backup and sync can be added without replacing feature logic.
- Plan stable local IDs, timestamps and sync metadata where appropriate, but do not build a sync engine until it is required.
- Store any future attachments in app-private storage and keep references in the local database.

### Initial local data model (planned)

| Table / entity | Purpose |
|---|---|
| subjects | Subject name, color/icon reference, description and timestamps |
| timetable_entries | Weekday, subject, start/end time and optional location/label |
| study_sessions | Subject, planned/actual start and end, duration and completion state |
| tasks | Assignment/task title, details, due date, priority, status and optional subject |
| exams | Subject, title, exam date/time, details and status |
| reminders | Reminder target, scheduled time, repeat settings and enabled state |
| notes | Title, content, optional subject relation and timestamps |
| study_activity | Daily study duration/session totals used for streaks and progress |

The final Drift schema, constraints, indexes, foreign keys and migration strategy will be documented alongside implementation. This table is a planning model, not a claim that database tables already exist.

## Development Roadmap

| Milestone | Scope | Status |
|---|---|---|
| M0 | Inspect permanent references and target repository | [~] Representative files inspected; deeper inspection continues as needed |
| M1 | Initialize project documentation and feature roadmap | [~] README and roadmap created |
| M2 | Flutter foundation source, Android scaffold, generated Stacked setup, theme, glass surface and dashboard design base | ☒ Implemented; GitHub Actions analysis and widget tests passed |
| M3 | Drift/SQLite database, schema, migrations and repositories | ☒ Initial schema, migration strategy, subject repository and tests implemented; CI verified |
| M4 | Subjects management | ☒ Dashboard subject list, create/edit/archive workflows and repository tests; CI run #15 passed |
| M5 | Weekly timetable | ☒ Recurring timetable repository, weekday selector, create/edit/remove UI, sorted entries and overlap validation; CI run #19 passed |
| M6 | Study session scheduling and tracking | ☒ Local session scheduling, lifecycle and actual-duration tracking; CI run #22 passed |
| M7 | Tasks, assignments and priorities | ☒ Task repository and dashboard workflows implemented; CI run #25 passed |
| M8 | Exams, countdowns and calendar | ☒ Exam CRUD/countdowns and date-based agenda implemented; CI run #29 passed |
| M9 | Notes and local reminders/notifications | ☒ Note CRUD and task/exam notifications implemented; CI run #32 passed |
| M10 | Streaks, progress and daily/weekly overview | ☒ Daily activity aggregation, current/longest streaks, today/week/lifetime metrics and seven-day dashboard chart; CI run #34 passed |
| M11 | UI polish, accessibility, testing, offline verification and Android release readiness | [~] UI/accessibility, CI tests, unsigned release APK and physical-device airplane-mode test passed; permanent application ID and production signing configuration remain |
| Future | Optional premium capabilities and optional Node.js sync backend | [ ] |

Milestones will be completed in small, verifiable increments. Before each next milestone, update this README, run relevant tests, inspect the diff, commit and push when authorized.

## Testing Strategy

- Run `flutter analyze` and relevant Flutter tests after implementation.
- Add unit tests for ViewModels, services, repositories and domain logic.
- Test Drift database creation, queries, constraints and migrations.
- Test feature flows including create, edit, delete/archive and completion.
- Verify core workflows with network access disabled.
- Verify reminder scheduling and behavior across app restarts and device time changes.
- Test navigation, loading, empty, error and success states.
- Check responsive layouts, contrast, accessibility and animation performance.
- Do not mark a feature complete until its behavior has been implemented and tested; record tests that could not be run and why.

## Backend and API

No backend repository or API is required for the initial release. Core features must not depend on a server. If cloud backup, synchronization or collaboration is approved later, design an optional Node.js/Express/CommonJS + Sequelize SQL service following the backend reference. Document endpoints, authentication, validation, conflict handling and deployment before implementing it.

## Installation and Setup

Flutter source, Android host project and generated Stacked files are present. GitHub Actions is configured to run `flutter pub get`, Stacked code generation, `flutter analyze` and `flutter test` on pushes and pull requests. If running locally, use the same commands from the repository root. No backend setup is needed for the initial release.

## Known Issues and Blockers

- [x] Android platform host project is present.
- [x] Stacked generated route and locator files are present; CI successfully regenerated them.
- [x] GitHub Actions run #5 passed dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos`, and `flutter test` on Flutter 3.50.1 / Dart 3.14.0. Local execution remains unavailable because this environment has no Flutter/Dart SDK.
- [x] Drift database foundation: eight domain tables, schema version 1, foreign-key setup, initial migration strategy, subject repository and in-memory repository tests. GitHub Actions run #9 passed analysis and the full test suite after explicit service registration.
- [x] Subject management: create, update, archive and permanent-delete repository behavior is covered by in-memory tests; dashboard startup is covered by a widget test. GitHub Actions run #15 passed all six tests.
- [ ] Remaining feature-specific repositories and CRUD tests will be added with their feature milestones; migration upgrade paths are pending until schema changes are introduced.
- [ ] Current SVG illustration is a lightweight layered vector with a floating/tilt animation; richer per-feature icon set remains pending.
- [ ] Production Android signing and the permanent application ID are not configured. The current `com.freelince.study_planner` ID must be replaced with the owner's chosen unique ID before store publication; signing credentials must remain outside Git.
- [x] Physical-device airplane-mode verification passed on 2026-12-04, as confirmed by the project owner.
- [x] GitHub Actions run #43 (`47192136807`) passed dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos`, all 38 tests and the Android release APK build. This verifies unsigned release packaging in CI, not production signing or store readiness.

## Development Progress

| Area | Flutter | Backend | Testing |
|---|---|---|---|
| Repository/documentation | [~] README roadmap created | N/A | Not applicable |
| Flutter foundation / dashboard design base | ☒ Source, Android host and generated Stacked files committed; app bootstrap wired to Stacked router | N/A | CI run #5: dependency resolution, code generation, analysis and widget tests passed |
| Local database | ☒ Drift schema v1, migration strategy, subject repository and explicit Stacked service registration | N/A | CI run #9: dependency resolution, code generation, analysis and tests passed |
| Subject management (M4) | ☒ Dashboard workflows and repository operations implemented | N/A | CI run #15: analysis succeeded; all 6 tests passed |
| Weekly timetable (M5) | ☒ Weekly schedule UI and repository operations implemented | N/A | CI run #19: code generation, analysis and tests passed |
| Study sessions (M6) | ☒ Session planning, lifecycle actions and duration tracking implemented | N/A | CI run #22: dependency installation, code generation, analysis and tests passed |
| Tasks and assignments (M7) | ☒ Task CRUD, due dates, subject links, completion and priorities implemented | N/A | CI run #25: code generation, analysis and widget tests passed |
| Exams and calendar (M8) | ☒ Exam CRUD/countdowns and date-based daily agenda implemented | N/A | CI run #29: dependency installation, code generation, analysis and widget tests passed |
| Notes and reminders (M9) | ☒ Note CRUD, task/exam reminder scheduling and daily/weekly repeat options implemented | N/A | CI run #32: dependency installation, code generation, analysis and full test suite passed |
| Streaks, progress and daily/weekly overview (M10) | ☒ Implemented | N/A | CI run #34: code generation, analysis and full test suite passed |
| Offline verification | ☒ Owner confirmed the app worked in airplane mode on a physical Android device | N/A | Manual device test passed 2026-12-04 |
| Premium / cloud sync | Future | Future / optional | Not run |

## Development History

### 2026-11-30 — Project baseline and roadmap

- Confirmed the target repository resolves to `ShaheenDevs/Study-Planner`, public, default branch `main`; connected GitHub permissions report push access.
- Confirmed the repository initially contained only the README; no existing application code was overwritten.
- Revisited the permanent Flutter and Node.js reference repositories and inspected their manifests and representative architecture files.
- Recorded the Study Planner feature list, offline-first architecture, free/premium boundaries, visual design direction and development roadmap.
- Commit: `c6f422939f154b89ad8f1dae19a93b83bf381e69`.

### 2026-11-30 — M2 Flutter foundation (partial)

- Added Flutter package configuration with Stacked, stacked_services and flutter_svg; added analyzer rules and Flutter/Dart ignores.
- Added the Stacked app declaration and a `StackedView` / `BaseViewModel` dashboard foundation.
- Added pastel blue/lavender/mint theme tokens, reusable frosted-glass surface and gradient backdrop.
- Added a layered SVG book illustration with a subtle floating/tilt animation.
- No study feature workflow, database or backend was fabricated; feature implementation remains pending.
- Local tests: not run because Flutter and Dart SDKs are not installed in the execution environment.
- GitHub Actions run #5 on 2026-11-30: dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos` and `flutter test` all passed on Flutter 3.50.1 / Dart 3.14.0. Local tests remain unavailable because Flutter/Dart are not installed in the execution environment.
- Foundation source commit: `127f744a0ee6b818babe52b77d58b348414255bc` (later README and bootstrap commits record the final state).

### 2026-11-30 — M3 local database foundation (in progress)

- Added Drift and SQLite dependencies plus app-private database file initialization.
- Added schema version 1 with tables for subjects, timetable entries, study sessions, tasks, exams, reminders, notes and daily study activity.
- Added foreign-key relationships, deletion behavior and basic database constraints.
- Added the first SubjectRepository with active-subject streaming, create, update, archive and delete operations.
- Added in-memory tests for subject creation, archive filtering and input trimming.
- Registered LocalDatabase and SubjectRepository in the Stacked service locator configuration.
- GitHub Actions run #9 (`46477329265`) passed dependency resolution, Drift/Stacked code generation, `flutter analyze --no-fatal-infos` and `flutter test`, including the in-memory database/repository tests.
- Commit: `edb4351d5274d2b9c4d42e63aa5df15a1a9fa8b4`.
- GitHub Actions run #8 initially failed analysis because the generated Stacked locator omitted constructor-dependent services. `main.dart` now explicitly registers `LocalDatabase` and `SubjectRepository` after generated setup. GitHub Actions run #9 passed dependency resolution, code generation, analysis and the complete Flutter test suite; M3 is complete.

### 2026-11-30 — M2 Flutter foundation verified

- Fixed the analyzer issue and configured CI to allow Flutter SDK informational diagnostics while still failing on warnings/errors.
- Verified GitHub Actions run #5 (`46456855358`): dependency installation, Stacked code generation, Flutter analysis and widget tests all completed successfully.
- CI environment: Flutter 3.50.1 / Dart 3.14.0. All job steps reported success.
- M2 is now complete. Local test execution remains unavailable because Flutter/Dart are not installed in the development container.
- Next milestone: M3 — Drift/SQLite schema, migrations and repository layer.

## Project Rules

- Preserve existing functionality; do not add, remove or silently alter features.
- Inspect repository state before changes and preserve user work.
- Follow the permanent Master Project Development Prompt and reference conventions.
- Keep core functionality offline and avoid unnecessary backend/authentication dependencies.
- Never commit secrets or production credentials. Use environment examples with dummy values if a backend is added.
- Review changed files and diffs, run relevant tests, update this README and report only verified commit/push results.


### 2026-11-30 — M3 service registration correction

- Investigated GitHub Actions run #8. Dependency installation and Drift/Stacked code generation succeeded; analysis failed because the generated locator contained no registrations for the database and repository, leaving the generated locator without the required constructor wiring.
- Moved these two constructor-dependent registrations to explicit Stacked locator registrations immediately after `setupLocator()` in `main.dart`, preserving the generated route/locator bootstrap.
- Removed the ineffective dependency declarations from the generator annotation to avoid implying they are generated.
- Tests: not yet rerun after this fix; the next GitHub Actions run is the verification gate.


### 2026-11-30 — M3 local database foundation verified

- Verified GitHub Actions run #9 (`46477329265`) on commit `ab1067697de19cc65e7908f4dfbc3edbd336cb0c`: dependency installation, Drift/Stacked generation, Flutter analysis and the full test command all passed.
- Confirmed the test suite includes the in-memory local database and SubjectRepository tests for create/watch, archive filtering and trimmed subject names.
- Confirmed explicit Stacked registration for LocalDatabase and SubjectRepository is present and generated route files regenerate successfully.
- M3 initial database foundation is complete. Additional feature-specific repositories and schema migrations will be introduced alongside the relevant feature milestones as the data model evolves.
- Local Flutter/Dart execution remains unavailable in this environment; CI is the verified test environment.


### 2026-11-30 — M4 subject management (in progress)

- Added an offline subject list to the dashboard, backed by the Drift SubjectRepository stream.
- Added create and edit dialogs with required-name validation and optional descriptions.
- Added archive action; archived subjects are removed from the active list by the repository query.
- Expanded in-memory repository tests for update (including description) and permanent deletion.
- Added widget-test locator setup for the database-backed dashboard.
- Commits: `4848be94221420ee6eaaa7b291b99be101c941e3`, `f5daf5bdae8845d0242d76346d49545a73ede5bd`.
- CI verification is pending; M4 must not be marked complete until analysis and tests pass.


### 2026-11-30 — M4 subject management verified

- Completed the dashboard subject list backed by the Drift SubjectRepository stream.
- Added subject creation and editing dialogs with required-name validation and optional descriptions, plus an archive action.
- Confirmed repository coverage for create/watch, archive filtering, update, permanent delete and name trimming.
- Fixed the dashboard widget test teardown by disposing the animated dashboard and allowing the Drift stream-close timer to complete.
- Removed an SVG filter unsupported by the Flutter test renderer while preserving the book illustration.
- GitHub Actions run #15 (`46481471998`) on commit `253af54992d5b6657a4167ae521db1ee7b4ed289` passed dependency installation, Stacked/Drift code generation, `flutter analyze --no-fatal-infos`, and `flutter test`.
- Test result: 6 tests passed (5 local database/repository tests and 1 dashboard widget test). Analysis reported informational SDK deprecation notices only; the CI analysis step succeeded.
- M4 is complete. Next milestone: M5 — weekly study timetable.


### 2026-12-01 — M5 weekly timetable verified

- Inspected and reused the existing Drift timetable table: each entry stores a subject, weekday (1 Monday through 7 Sunday), start/end minute offsets, optional label/location and active state. No schema migration or database version bump was required.
- Added a dedicated TimetableRepository with weekday filtering, chronological ordering, create/update/delete operations, time validation and overlap protection. Adjacent non-overlapping periods are allowed.
- Added a weekly timetable dashboard section with a Monday–Sunday selector, subject-linked recurring study periods, time pickers, optional labels/locations, edit and confirmed remove actions, loading/empty/error states.
- Added in-memory repository tests covering weekday filtering/order, updates, deletion, adjacent periods, overlap rejection and invalid time ranges. The dashboard widget test also verifies the timetable section is present.
- Fixed async exception assertions so validation tests await the returned futures, and normalized 24-hour minute offsets when initializing time pickers.
- GitHub Actions run #19 (`46496921673`) on commit `50b77b3a1eedf43b93e55eb559e51a1bfad052b3` passed dependency installation, Stacked/Drift code generation, `flutter analyze --no-fatal-infos`, and `flutter test`.
- M5 is complete. Next milestone: M6 — study session scheduling and tracking.


### 2026-12-01 — M6 study sessions (in progress)

- Reused the existing Drift study_sessions table and its planned/actual timestamps, duration, status, optional subject and notes fields; no schema change was required.
- Added StudySessionRepository scheduling, start, complete and cancel operations with title/time validation and actual duration recording.
- Added a dashboard study sessions section with subject or general-study selection, date/time scheduling, optional notes, session status, start/complete and cancel actions.
- Added in-memory tests for scheduling, note normalization, start/complete duration tracking, cancellation and invalid state/time handling.
- GitHub Actions verification is pending; M6 remains open until analysis and tests pass.


### 2026-12-01 — M6 study sessions verified

- Reused the existing Drift study_sessions table; no schema migration or database version bump was needed.
- Added StudySessionRepository operations to schedule subject-linked or general sessions, start planned sessions, complete running sessions with actual duration, and cancel planned sessions.
- Added the dashboard study sessions section with session planning, optional subject and notes, status display and lifecycle actions.
- Added in-memory repository tests for scheduling and normalization, start/complete duration tracking, cancellation, invalid titles/time ranges and invalid state transitions.
- The first M6 CI run (#21, `46604708316`) exposed a validation test failure because a synchronous validation exception was not being captured as an asynchronous Future error. Updated the repository scheduling method to be async so validation failures are surfaced through its Future.
- Fix commit: `aa1d2b2648bd7d828cff76233a8e66c491761f60`.
- GitHub Actions run #22 (`46655403558`) on the fix commit passed dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos`, and the complete `flutter test` suite. All workflow steps succeeded.
- M6 is complete. Next milestone: M7 — tasks, assignments and priorities.


### 2026-12-03 — M7 tasks and assignments verified

- Reused the existing Drift tasks table (schema version 1); no migration or database version bump was needed.
- Added TaskRepository operations for task creation, editing, completion/reopening and deletion, including title and priority validation, optional subject links, details and due dates.
- Added a dashboard Tasks & assignments section with Open/Completed/All filters, priority and due-date indicators, subject labels, add/edit dialogs, completion checkboxes and confirmed deletion.
- Added in-memory repository tests for create/normalization, subject deletion behavior, update, completion/reopening, deletion and validation. Fixed the test fixture's invalid Dart string repetition expression before verification.
- GitHub Actions run #25 (`46660523435`) on commit `07228fcb2e0920717a14a030bde26b4a232ce88a` passed dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos`, and the complete widget/test suite. All workflow steps succeeded.
- M7 is complete. Next milestone: M8 — exams, countdowns and calendar.


### 2026-12-03 — M8 exams and study calendar (in progress)

- Reused the existing Drift exams table (schema version 1); no schema migration or database version bump was needed.
- Added ExamRepository operations for create, edit, chronological streaming and deletion, with title validation, optional subject links and normalized details.
- Added an Exams & countdowns dashboard section with exam date/time, subject labels, day countdowns, add/edit and confirmed delete workflows.
- Added a Study calendar date picker and selected-day agenda combining exams, task due dates and planned study sessions.
- Added in-memory repository tests for creation/normalization, chronological ordering, update/delete, subject deletion behavior and invalid titles; extended the dashboard widget test for both new sections.
- Code commit: `1007a7e6dbc916d65422afa6a6ed4f6bea6225f1`.
- GitHub Actions verification is pending; M8 remains in progress until dependency installation, code generation, analysis and tests pass.


### 2026-12-03 — M9 notes and local reminders (in progress)

- Reused the existing Drift Notes and Reminders tables (schema version 1); no database migration or version bump was needed.
- Added NoteRepository create/update/delete and updated-time ordering, with optional subject links and title validation.
- Added ReminderRepository for future task/exam reminders, scheduled-time ordering, one-time/daily/weekly repeat rules, target validation and reminder cleanup when a target is removed.
- Added a local notification service using the device time zone, runtime notification permission requests and inexact scheduling to avoid requiring exact-alarm access.
- Added dashboard note and reminder sections, note create/edit/delete, task/exam reminder scheduling and reminder deletion.
- Added Android notification and reboot receiver declarations plus Java API desugaring configuration.
- Added in-memory repository tests and expanded the dashboard widget test. GitHub Actions verification is pending; M9 remains in progress until analysis and all tests pass.

### 2026-12-03 — M8 exams, countdowns and study calendar verified

- Reused the existing Drift exams table (schema version 1); no migration or database version bump was required.
- Added ExamRepository create, edit, chronological streaming and delete operations, with title validation, optional subject links and normalized details.
- Added dashboard exam management with date/time, subject labels, countdown states, add/edit and confirmed deletion.
- Added a date-based study calendar agenda combining exams, task due dates and planned study sessions.
- Corrected the initial CI wiring failure by adding exam CRUD operations to DashboardViewModel and registering ExamRepository in app startup and widget-test setup.
- Fix commit: `33723f9871815492c081eb76fef34c070178c895`.
- GitHub Actions run #29 (`47112818628`) on the fix commit passed dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos`, and the complete widget/test suite. All workflow steps succeeded.
- M8 is complete. Next milestone: M9 — notes and local reminders/notifications.


### 2026-12-03 — M9 CI analysis correction (in progress)

- GitHub Actions run #31 (`47128302574`) installed dependencies and regenerated Stacked files successfully, then failed at Flutter analysis before tests could run.
- The analyzer identified breaking API changes in `flutter_local_notifications` 22: initialization, scheduling and cancellation now require named arguments.
- Updated the local notification service to use the v22 named-parameter API. M9 remains in progress until the follow-up CI run passes analysis and the full test suite.


### 2026-12-03 — M9 notes and local reminders verified

- Reused the existing Drift Notes and Reminders tables (schema version 1); no database migration or version bump was required.
- Implemented note create/update/delete with optional subject links, plus task/exam reminders with one-time, daily and weekly scheduling.
- Added local notifications using the device time zone, runtime notification permission handling, inexact scheduling and Android reboot rescheduling declarations.
- Corrected the `flutter_local_notifications` v22 named-parameter API after CI run #31 exposed the breaking API changes.
- Fix commit: `3c335d1204ad4da29fb651a35fc55b3d4ed1986e`.
- GitHub Actions run #32 (`47133321897`) on the fix commit passed Flutter setup, dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos` and the complete `flutter test` suite. All workflow steps succeeded.
- M9 is complete. Next milestone: M10 — streaks, progress and daily/weekly overview.


### 2026-12-03 — M10 streaks, progress and activity overview verified

- Reused the existing Drift StudyActivities table (schema version 1); no schema migration or database version bump was needed.
- Updated study-session completion to record daily completed-session totals and minutes transactionally.
- Added current and longest streak calculations, today/week/lifetime minutes and session totals, and a seven-day weekly activity chart on the dashboard.
- Added repository tests for daily/weekly aggregation, streak continuity, yesterday-as-latest activity and missed-day behavior.
- GitHub Actions run #34 (`47147000948`) on code commit `75d648540e141ee4b3eb2eac7db216a0508ca49a` passed dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos`, and the complete `flutter test` suite. All workflow steps succeeded.
- M10 is complete. Next milestone: M11 — UI polish, accessibility, offline verification and Android release readiness.


### 2026-12-03 — M11 UI, accessibility and Android release readiness (in progress)

- Reworked the dashboard content container for narrow, tablet and desktop widths with a centered maximum content width.
- Replaced non-functional menu/profile decoration with clear app branding and an accessible offline status indicator.
- Improved shared text/button/input styling and increased contrast for muted and primary text.
- Updated the welcome illustration animation to stop when the operating system requests reduced motion.
- Added semantic labels for weekly activity bars and a narrow-screen dashboard accessibility smoke test.
- Added Android release-signing configuration that reads local, ignored android/key.properties; production credentials are not stored in the repository.
- Added an unsigned release APK build to CI for Android packaging verification. Production signing and store-specific application ID remain owner configuration items.
- M11 remains in progress until CI, release packaging, offline verification and accessibility checks are complete.
- GitHub Actions run #40 (`47153874490`) passed dependency installation, Stacked code generation and analysis; 37 tests passed and the narrow-screen accessibility widget test failed at teardown because a SemanticsHandle remained active. The Android release APK step was skipped.
- Reworked the narrow-screen test to assert the `Semantics` widget's accessible label directly, avoiding a manually retained semantics handle while still checking the offline status label.
- GitHub Actions run #41 (`47158506556`) passed dependency installation, Stacked generation, analysis and all 38 tests. Android release packaging then failed because Android Gradle Plugin 9.1.0 was below Flutter 3.50.1's minimum supported 9.1.1.
- Updated the Android Gradle Plugin declaration to 9.1.1; release APK verification is pending.
- GitHub Actions run #42 (`47160810685`) passed dependency installation, Stacked generation, analysis and all 38 tests. The release APK task failed because Android resource shrinking was enabled without code shrinking.
- Explicitly disabled release resource shrinking alongside the existing disabled minification setting; release APK verification is pending.


### 2026-12-04 — M11 Android release APK CI verification

- GitHub Actions run #43 (`47192136807`) on commit `7e76d29abd8722483a7fc2286564ee95e0b3157c` completed successfully.
- Verified successful dependency installation, Stacked code generation, `flutter analyze --no-fatal-infos`, all 38 tests and the Android release APK build.
- This confirms CI can package an unsigned release APK after upgrading Android Gradle Plugin to 9.1.1 and explicitly disabling resource shrinking while minification is disabled.
- M11 remains in progress: a physical Android device must still be tested in airplane mode, and the owner must provide a permanent unique application ID and production signing credentials (kept outside Git) before store release.
- CI run: [GitHub Actions run #43](https://github.com/ShaheenDevs/Study-Planner/actions/runs/47192136807).


### 2026-12-04 — M11 physical-device offline verification passed

- The project owner confirmed that the app passed a physical Android device test with airplane mode enabled.
- Recorded the manual offline verification result in the M11 roadmap, known issues and development progress sections.
- M11 remains open only for owner release configuration: choose a permanent unique Android application ID and configure production signing credentials locally or through a secure CI secret store. Do not send keystore passwords or private signing files in chat or commit them to Git.
