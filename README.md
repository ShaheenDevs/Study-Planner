# Study Planner

An offline-first Flutter study planning and productivity app for Android. Study Planner helps students organize subjects, plan weekly timetables, schedule study sessions, manage assignments and exams, keep notes, and understand their study progress.

> **Project status:** Flutter foundation source, Android platform scaffold and generated Stacked route/locator files are present. The app entry point now follows the reference repository's Stacked router and locator bootstrap. Flutter analysis and tests remain unverified because the current execution environment has no Flutter/Dart SDK. Feature statuses below reflect the actual repository state; a feature is not complete merely because its UI is present.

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

- [ ] Subject management: create, edit, archive/delete and organize subjects.
- [ ] Weekly study timetable: create and manage recurring weekly schedule entries.
- [ ] Study session scheduling and tracking: plan sessions and record completed study time.
- [ ] Assignment and task management: create, update, complete and organize work.
- [ ] Exam scheduling and countdowns.
- [ ] Study reminders and local notifications.
- [ ] Task priority management.
- [ ] Subject-wise and general study notes.
- [ ] Calendar view for study plans, tasks and exams.
- [ ] Study streak tracking.
- [ ] Study progress tracking.
- [ ] Daily and weekly study activity overview.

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
| M2 | Flutter foundation source, Android scaffold, generated Stacked setup, theme, glass surface and dashboard design base | [~] Source and generated files committed; Flutter analysis/tests await an SDK-enabled environment |
| M3 | Drift/SQLite database, schema, migrations and repositories | [ ] |
| M4 | Subjects management | [ ] |
| M5 | Weekly timetable | [ ] |
| M6 | Study session scheduling and tracking | [ ] |
| M7 | Tasks, assignments and priorities | [ ] |
| M8 | Exams, countdowns and calendar | [ ] |
| M9 | Notes and local reminders/notifications | [ ] |
| M10 | Streaks, progress and daily/weekly overview | [ ] |
| M11 | UI polish, accessibility, testing, offline verification and Android release readiness | [ ] |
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
- [ ] Flutter analysis currently fails on one unused import and Flutter SDK deprecation info diagnostics; widget tests were skipped after analysis failed. CI is configured to allow SDK informational diagnostics while still failing on warnings/errors.
- [ ] Core feature workflows and local database remain pending.
- [ ] Final Drift schema and migration details await implementation.
- [ ] Current SVG illustration is a lightweight layered vector with a floating/tilt animation; richer per-feature icon set remains pending.

## Development Progress

| Area | Flutter | Backend | Testing |
|---|---|---|---|
| Repository/documentation | [~] README roadmap created | N/A | Not applicable |
| Flutter foundation / dashboard design base | [~] Source, Android host and generated Stacked files committed; app bootstrap wired to Stacked router | N/A | CI: dependency resolution and code generation passed; analysis failed; widget tests skipped |
| Local database | Pending | N/A | Not run |
| Core features | Pending | N/A | Not run |
| Offline verification | Pending | N/A | Not run |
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
- GitHub Actions on 2026-11-30: `flutter pub get` and Stacked code generation passed on Flutter 3.50.1 / Dart 3.14.0. `flutter analyze` failed due one unused import plus SDK deprecation info diagnostics; widget tests were skipped. Fix is in progress; M2 remains incomplete.
- Foundation source commit: `127f744a0ee6b818babe52b77d58b348414255bc` (later README and bootstrap commits record the final state).

### 2026-11-30 — CI diagnostics and cleanup (in progress)

- Inspected the first GitHub Actions logs. Dependency installation and Stacked generation succeeded.
- Identified an unused import in `glass_surface.dart`; Flutter 3.50.1 also reports informational deprecation diagnostics for `package:flutter/material.dart` imports.
- Updated CI to treat SDK informational diagnostics as non-fatal while preserving failure on analyzer warnings/errors; widget tests must still run after analysis.
- M2 remains open until a clean CI run completes both analysis and widget tests.

## Project Rules

- Preserve existing functionality; do not add, remove or silently alter features.
- Inspect repository state before changes and preserve user work.
- Follow the permanent Master Project Development Prompt and reference conventions.
- Keep core functionality offline and avoid unnecessary backend/authentication dependencies.
- Never commit secrets or production credentials. Use environment examples with dummy values if a backend is added.
- Review changed files and diffs, run relevant tests, update this README and report only verified commit/push results.
