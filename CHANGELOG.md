# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.3.1] — 2026-12-04

The **downloadable-APK release**: no app-code changes — CI output you can
actually install.

### Added

- **ci(release):** `release.yml` builds the release APK on every `v*` tag
  push and attaches it to the matching GitHub release (optional upload
  keystore via `APK_KEYSTORE_*` secrets; debug-key fallback otherwise).
- **ci:** the `Build debug APK` job uploads `app-debug.apk` as the
  `habitflow-debug-apk` artifact (14-day retention).

### Changed

- Version 1.3.1+5; docs synced.

## [1.3.0] — 2026-12-04

The localization release: HabitFlow now speaks English **and** हिंदी.

### Added

- **feat(l10n):** English + Hindi message catalogs (`lib/l10n/*.arb`, 120
  messages each) behind the generated `AppLocalizations`; every UI string
  resolves through them.
- **feat(settings):** language selector (Auto / English / हिंदी), persisted
  with `shared_preferences` and applied via `MaterialApp.locale`. Auto
  follows the device language.
- **feat(entities):** `Goal.copyWith` sentinel — `endDate` can now be cleared
  with an explicit null (same pattern as `Habit`).
- **ci:** `flutter gen-l10n` step before analyze/test; new **Build debug
  APK** job; Codegen workflow regenerates localization files too.

### Changed

- Test suite 70 → 72 (Goal `copyWith` clearing, language-switch flow).

## [1.2.0] — 2026-12-04

The data-integrity release: completion history moves into its own table
(first Drift migration), streaks can no longer go stale, and Statistics
grows longer-range charts.

### Added

- **feat(db):** `habit_completions` table — one `yyyy-MM-dd` row per
  completed day, replacing the denormalized pipe-separated
  `completion_dates` column. First schema migration (`schemaVersion`
  1 → 2): the upgrade creates the table and backfills it from the legacy
  column with a recursive-CTE tokenizer; the old column is kept but unused.
- **feat(stats):** chart range selector in Statistics — Week (7 daily
  bars), Month (last 30 days) and Year (last 12 months).
- **feat(habits):** "Backfill days" action on every habit card — tap past
  days in a 21-day window to recover a broken streak; older completions
  outside the window are preserved.
- **test:** v1→v2 migration test that recreates the legacy schema by hand
  and verifies the backfill (dedup, empty cells, single dates).

### Fixed

- **fix(streaks):** streaks are recomputed from the completions table on
  every read and only live while the most recent completion is today or
  yesterday — an abandoned habit no longer shows a stale count.
- **fix(db):** habit lists now have a deterministic order (sorted by id).
- **fix(db):** deleting a habit removes its completion rows explicitly
  (the child table deliberately has no foreign key — `REPLACE INTO` on the
  parent would cascade away the whole history).

### Changed

- `DriftHabitRepository` keeps completion rows in sync as a transactional
  diff (insert missing, delete removed) instead of rewriting one text
  column.

## [1.1.0] — 2026-12-04

The settings-and-backups release: preferences survive restarts, habits with a
scheduled time can remind you, and exported CSV backups can be restored.

### Added

- **Persisted settings** — theme choice and the reminders flag are stored in
  `shared_preferences` and re-applied on launch (v1.0 shipped the dark-mode
  toggle as session-only). The Settings screen replaces the binary toggle with
  a System / Light / Dark segmented control.
- **Daily habit reminders** — opt-in per app ("Daily reminders" in Settings):
  every habit with a scheduled time gets a daily local notification
  (`flutter_local_notifications`, dedicated channel, inexact alarms — no
  exact-alarm permission required). The schedule is re-synced on launch, after
  every habit add/edit/delete, and when the setting changes. Enabling asks for
  the Android 13+ `POST_NOTIFICATIONS` permission.
- **CSV import** — Settings → "Import data (CSV)" opens the system file picker
  and restores a previously exported backup. The merge is additive and
  case-insensitive by name: existing habits/goals are skipped, missing tags
  are created, streaks are recomputed from imported history, and a summary
  snackbar reports what was added vs. skipped.
- **Drift regression tests** — `test/drift_repositories_test.dart` runs the
  real repositories against an in-memory SQLite database.
- **In-app version constant** (`lib/core/utils/app_info.dart`) shown in
  Settings instead of a hardcoded string.

### Fixed

- **Creating a second habit or goal failed on real devices.** The Drift
  repositories passed an explicit `id: 0` on insert; SQLite stored rowid 0 and
  rejected every later insert with a primary-key violation. Inserts now omit
  the id so the database assigns it. (The in-memory fakes re-assign ids
  themselves, which is why 36 tests never caught it.)
- **Renaming a tag left habits showing the old name.** Habits reference tags
  by name, so `RenameTagUseCase` now rewrites the old name on every habit that
  used it, and the controller invalidates the habits list too.
- **Goal "undo a day" / reopen was unreachable.** `DecrementGoalProgressUseCase`
  existed since v1.0.0 but no widget called it; goal cards now have an undo
  button (disabled at zero days).
- **Duplicate tag names crashed silently.** Adding or renaming to an existing
  name (case-insensitive) now shows an inline snackbar error instead of an
  unhandled database constraint error.
- **CSV export could share an empty file** if tapped while the lists were still
  loading; Settings now awaits the provider futures.

### Changed

- New dependencies: `shared_preferences`, `flutter_local_notifications`,
  `timezone`, `flutter_timezone`, `file_selector`.
- Test suite: 36 → **59 tests** across six files (new CSV-import and
  Drift-repository suites; widget suite extended to 16).
- `themeModeProvider` moved from `core/providers` (session `StateProvider`) to
  `data/providers/settings_providers.dart` as a persisted `Notifier`.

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
