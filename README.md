# HabitFlow

> An offline-first habit tracker for Android. Your data stays on this device.

HabitFlow helps you build routines: track daily habits, keep streaks, work
toward multi-day goals, and group everything with tags — all stored locally in
a SQLite database. There is no account, no server, and no network access: the
app is *structurally incapable* of sending your data anywhere.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)
![Flutter](https://img.shields.io/badge/Flutter-3.19%2B-02569B?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-minSdk%2024-3DDC84?logo=android&logoColor=white)
![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)

---

## Features

- **Habits** — add, edit, delete, search and complete habits. Completing a day
  updates your streak automatically; tap again to undo. Missed a day? **Backfill
  days** from the habit's menu marks past days completed so the streak recovers.
- **Daily reminders** — opt in from Settings and every habit with a scheduled
  time fires a local notification at that time, every day (Android 13+
  permission requested on first enable).
- **Goals** — multi-day targets (1–3650 days) with a live progress bar. Mark a
  day complete and the goal closes out once you hit your target — then undo a
  day to reopen it and keep going.
- **Statistics** — headline numbers (total habits, completed today, best
  streak, completions this week) plus a completion chart you can switch
  between **week**, **month** (30 days) and **year** (12 months).
- **Honest streaks** — a streak only lives while your latest completion is
  today or yesterday; abandoned habits reset to 0 instead of showing a stale
  count.
- **Tags** — lightweight labels to organise habits; create, rename (habits
  follow the rename), or delete them.
- **Data export & import** — share everything as a CSV file from Settings, and
  restore a backup later with the system file picker. Imports are additive:
  duplicates are skipped, streaks are recomputed.
- **Theme & reminders persistence** — System / Light / Dark choice survives
  restarts (stored locally with `shared_preferences`).
- **English + हिंदी** — Settings → Language (Auto / English / हिंदी); the
  choice persists, and Auto follows your device language. All 120 UI strings
  live in ARB catalogs, so more languages are drop-in.
- **Offline-first** — all data lives in a local SQLite database (via Drift);
  no network permissions are declared.

## Screenshots

> Screenshots go here. Drop images into `docs/screenshots/` and reference them
> from this section, e.g.:
>
> ```md
> <img src="docs/screenshots/habits.png" width="260" alt="Habits tab">
> <img src="docs/screenshots/statistics.png" width="260" alt="Statistics tab">
> ```

## Architecture

```
lib/
  core/          Theme, shared date/time utilities, CSV export, settings
  domain/        Entities and use cases (business rules, streak logic)
  data/          Drift/SQLite schema, repositories, Riverpod providers
  presentation/  Material 3 UI: shell, habits, goals, stats, tags, settings
```

HabitFlow follows a **clean / onion architecture**: dependencies point inward,
and each layer knows nothing about the layers above it.

- **Domain** — immutable `Habit`, `Goal` and `Tag` models plus pure-Dart use
  cases (`ToggleHabitCompletionUseCase`, `IncrementGoalProgressUseCase`, …).
  No Flutter imports, so business rules are trivially testable.
- **Data** — abstract repository interfaces hide the storage backend; the
  `Drift*Repository` classes are the only code that touches SQLite. Riverpod
  controllers call use cases and invalidate their list provider after every
  mutation.
- **Presentation** — one page per feature, all hosted in an `IndexedStack`
  shell so tab state (scroll position, search text) survives tab switches.

**Data flow for a mutation** (e.g. toggling a habit):

```
HabitCard.onToggle
  → habitControllerProvider.toggleCompletion(habit, day)
  → ToggleHabitCompletionUseCase(repository).call(...)   // business rule
  → DriftHabitRepository.updateHabit(...)                // write to SQLite
  → ref.invalidate(habitsProvider)                       // refresh UI
  → FutureProvider rebuilds → pages re-read the new list
```

## Tech stack

| Layer | Choice |
|---|---|
| Language | Dart (Flutter) |
| UI | Material 3, seeded color scheme |
| State management | [Riverpod 2.x](https://riverpod.dev/) (providers + controllers) |
| Persistence | [Drift](https://drift.simonbinder.eu/) (type-safe SQLite, WAL journal mode) |
| Settings | `shared_preferences` (theme mode, reminders flag) |
| Charts | [fl_chart](https://github.com/imaNNeo/fl_chart) |
| Reminders | `flutter_local_notifications` + `timezone` / `flutter_timezone` |
| Export / import | `csv` + `share_plus` (share sheet) · `file_selector` (system picker) |

## Getting started

Prerequisites: Flutter **3.19+** and an Android toolchain (SDK 36 recommended,
minSdk 24).

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run          # launch on a connected device/emulator
```

Build a release APK:

```sh
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

### Release signing

Signing credentials live in `android/key.properties` (gitignored):

```
storePassword=…
keyPassword=…
keyAlias=…
storeFile=habitflow-release.jks
```

When `key.properties` is absent, release builds fall back to the debug key so
`flutter run --release` keeps working on a fresh checkout. **Never commit the
keystore or `key.properties`** — they are excluded in `android/.gitignore`.

## Testing

The suite has **72 tests** across six files:

- `test/date_utils_test.dart` — date/streak helpers
- `test/entities_test.dart` — domain model invariants
- `test/use_cases_test.dart` — business rules against in-memory fakes
- `test/widget_test.dart` — end-to-end widget flows
- `test/csv_import_test.dart` — backup parsing and merge behaviour
- `test/drift_repositories_test.dart` — real repositories against in-memory
  SQLite (catches SQL-level bugs the fakes cannot), including the v1→v2
  schema-migration backfill

```sh
flutter test
```

See [CONTRIBUTING.md](./CONTRIBUTING.md) for test-writing conventions.

## Documentation

- **[PROJECT_DOCUMENTATION.md](./PROJECT_DOCUMENTATION.md)** — full architecture,
  database schema, state management, security review, performance notes, and
  roadmap.
- **[RELEASE_NOTES.md](./RELEASE_NOTES.md)** — v1.2.0, v1.1.0 and v1.0.0
  release notes.
- **[CHANGELOG.md](./CHANGELOG.md)** — version history.
- **[AI_CONTEXT.md](./AI_CONTEXT.md)** — project context for AI coding assistants.
- **[CONTRIBUTING.md](./CONTRIBUTING.md)** — how to contribute.

## Roadmap

Planned (rough priority order):

- **v1.1** — ✅ shipped 2026-12-04: persisted settings · daily habit reminders ·
  CSV import
- **v1.2** — ✅ shipped 2026-12-04: `habit_completions` child table (first Drift
  migration) · longer-range charts · streak recovery / backfill
- **v1.3** — ✅ shipped 2026-12-04: English + हिंदी localization with a
  persisted language selector
- **v1.4+** — encrypted storage · optional cloud backup · locale-aware date
  formatting · home-screen widgets · app shortcuts

See the roadmap section of [PROJECT_DOCUMENTATION.md](./PROJECT_DOCUMENTATION.md)
for details.

## License

Released under the [MIT License](./LICENSE). Copyright © 2026 RUPESH.

---

*HabitFlow — an offline-first habit tracker. Your data stays on this device.*
