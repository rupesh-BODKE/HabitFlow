# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned (v1.1, in priority order)

- Persist the dark-mode preference across app restarts.
- Habit reminders via `flutter_local_notifications`.
- CSV import to restore backups.

## [1.0.0] — 2026-07-31

First production release. Feature-complete for v1.0.0: `flutter analyze` is
clean, all 36 tests pass, and release-signed APK + AAB artifacts build
successfully. See [RELEASE_NOTES.md](./RELEASE_NOTES.md) for the full notes.

### Added

- **Habits** — create, edit, delete and search habits with a
  validation-backed form dialog; optional scheduled time of day and optional
  tag; complete / undo with automatic streak recomputation.
- **Goals** — multi-day targets (1–3650 days) with an editable start date;
  increment/decrement progress; auto-completion at the target and reopen.
- **Statistics** — four headline cards (habits, completed today, best streak,
  completions this week) and a 7-day completion bar chart (`fl_chart`).
- **Tags** — create, rename and delete labels; deleting a tag removes it from
  every habit that uses it.
- **Settings** — dark-mode toggle (system default, light, or dark) and CSV
  export of all habits and goals via the system share sheet.
- **Offline-first persistence** — Drift/SQLite with WAL journal mode, a lazy
  single shared connection, and a clean on-dispose shutdown.
- **Release signing** — production keystore with a documented debug-key
  fallback for fresh checkouts.
- **CI** (GitHub Actions) — `pub get` → codegen → `flutter analyze` →
  `flutter test` on every push and PR.
- **Documentation** — `PROJECT_DOCUMENTATION.md`, `README.md` and
  `RELEASE_NOTES.md`.
- **Tests** — 36 tests across 11 date-utils, 6 entity, 10 use-case and 9
  widget suites, against in-memory repository fakes.

### Changed

- Rebuilt the app on a **clean / onion architecture**: `core` (theme, date
  utils, CSV export, settings) · `domain` (entities + use cases) · `data`
  (Drift repositories + Riverpod providers) · `presentation` (Material 3 UI).
- State management migrated to a **Riverpod controller pattern** — every
  mutation calls a use case and invalidates its list provider, so the UI
  always reflects the database.
- Upgraded `share_plus` from 7.x to 13.x and migrated to the
  `SharePlus.instance.share(ShareParams(...))` API.

### Fixed

- **Tag deletion now actually clears the tag from habits.** `Habit.copyWith`
  previously ignored `tag: null` (a null-merge kept the old value), so
  deleting a tag left it attached to habits. Fixed with an explicit
  "unset" sentinel so nullable fields can be cleared.
- **Stale `lastCompleted` after undoing a completion.** Toggling a habit back
  to incomplete no longer leaves yesterday's date on the card.
- **Release build failure on modern Android SDKs.** Upgrading `share_plus`
  and migrating to the new share API resolved the Android AAR metadata check
  at compileSdk 36.

### Security

- The app declares **no network permissions** in its manifest, so it is
  structurally incapable of sending data off-device.
- Signing credentials (`android/key.properties` and the keystore) are
  gitignored and never committed.

<!--
Keep the CHANGELOG updated with every user-visible change. Link entries to
the pull request that introduced them once the repository is public.
-->
