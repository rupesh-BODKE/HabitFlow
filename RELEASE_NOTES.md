# Release Notes

> HabitFlow — an offline-first habit tracker for Android. Your data stays on
> this device.

---

## v1.3.1 — 2026-12-04

The **downloadable-APK release** — same app as v1.3.0, but now the release
page actually ships an installable file.

### What's new

- **APK on every release** — pushing a `v*` tag now builds the release APK
  in CI and attaches it to the GitHub release automatically
  (`HabitFlow-v1.3.1.apk`). No more hunting through Actions runs.
- **Downloadable CI artifacts** — the `Build debug APK` job keeps the last
  14 days of debug APKs as downloadable artifacts.
- **Optional real signing** — add the `APK_KEYSTORE_BASE64`,
  `APK_STORE_PASSWORD`, `APK_KEY_PASSWORD` and `APK_KEY_ALIAS` repository
  secrets and releases get signed with your upload key, enabling stable
  in-place updates. Until then releases are signed with the CI debug key
  (installs fine; uninstall before switching to a differently signed build).

### Fixes

- Version metadata bumped to 1.3.1+5 and docs synced. No app-code changes
  versus v1.3.0.

---

## v1.3.0 — 2026-12-04

The **localization release**: HabitFlow now speaks English **and हिंदी**.

### What's new

- **English + हिंदी** — every screen, dialog, menu and error message is
  translated. Pick your language in Settings → Language: **Auto** (follows
  your device), **English**, or **हिंदी**. The choice persists across
  restarts.
- **Under the hood** — all UI strings moved into ARB message catalogs and
  resolve through Flutter's generated `AppLocalizations`; CI now generates
  them on every run and builds a debug APK to verify the Android build
  end to end.

### Fixes

- `Goal.copyWith` can now clear `endDate` with an explicit null (the same
  sentinel pattern `Habit` has always had).

---

## v1.2.0 — 2026-12-04

The **data-integrity release**: your completion history gets a table of its
own, streaks stop lying, and Statistics learns to look further ahead.

### What's new

- **Streaks that tell the truth** — a streak now only counts while your most
  recent completion is today or yesterday. Miss three days and the flame
  resets to 0 instead of showing a stale count. Streaks are recomputed from
  your completion history on every read, so they are always current.
- **Backfill missed days** — every habit's menu (⋮) has a new **"Backfill
  days"** action: tap the past days you actually completed in a 21-day
  window and save. Recover a streak you broke by forgetting to tap, and
  completions older than the window are never touched.
- **Longer-range charts** — Statistics' chart now switches between **Week**
  (7 days), **Month** (last 30 days) and **Year** (last 12 months) with a
  segmented control.
- **Upgraded storage (automatic)** — completion history moves from a
  single text column into a proper `habit_completions` table (one row per
  day). The migration runs once, on first launch after updating; your
  existing history, streaks and backups carry over untouched.

### Fixes

- Habit lists are now returned in a stable order.
- Deleting a habit also deletes its completion rows (no orphans).

---

## v1.1.0 — 2026-12-04

The **settings-and-backups release**: preferences survive restarts, habits
with a scheduled time can remind you, and exported CSV backups can be
restored.

### What's new

- **Settings that stick** — the theme choice (System / Light / Dark, now a
  segmented control) and the reminders flag are persisted with
  `shared_preferences` and re-applied on every launch. v1.0.0 reset the theme
  to system on restart.
- **Daily habit reminders** — enable "Daily reminders" in Settings and every
  habit with a scheduled time gets a daily local notification at that time.
  Built on `flutter_local_notifications` with a dedicated channel and
  inexact alarms (no exact-alarm permission needed). The schedule is
  re-synced on launch, after every habit add/edit/delete, and when the
  setting changes; enabling it requests the Android 13+ notification
  permission.
- **CSV import** — Settings → "Import data (CSV)" opens the system file
  picker and restores a previously exported backup. The merge is additive and
  case-insensitive by name: existing habits/goals are skipped, missing tags
  are created, streaks are recomputed from imported history, and a summary
  snackbar reports what was added vs. skipped.
- **Version shown in-app** — the Settings "About" row reads a single
  `appVersion` constant instead of a hardcoded string.

### Bug fixes

- **Creating a second habit or goal failed on real devices.** The Drift
  repositories passed an explicit `id: 0` on insert; SQLite stored rowid 0
  and rejected every later insert with a primary-key violation. Inserts now
  omit the id so the database assigns it. New Drift regression tests run the
  real repositories against in-memory SQLite.
- **Renaming a tag left habits showing the old name.** Habits reference tags
  by name, so renames now propagate to every habit that used the tag.
- **Goal "undo a day" / reopen was unreachable** — the use case existed since
  v1.0.0 but no widget called it; goal cards now have an undo button.
- **Duplicate tag names** (add or rename, case-insensitive) show a clear
  snackbar error instead of an unhandled database constraint failure.
- **CSV export could share an empty file** when tapped while the lists were
  still loading; Settings now awaits the data.

### Technical changes

- New dependencies: `shared_preferences`, `flutter_local_notifications`,
  `timezone`, `flutter_timezone`, `file_selector`. The app remains
  **offline**: no network permissions were added (only
  `POST_NOTIFICATIONS`, which posts local notifications).
- `themeModeProvider` moved from `core/providers` to
  `data/providers/settings_providers.dart` as a persisted `Notifier`; new
  `SettingsRepository`, `ReminderScheduler` (platform + no-op implementations)
  and `BackupImportService`.
- Test suite: 36 → **59 tests** across six files (11 date-utils, 6 entity,
  11 use-case, 16 widget, 8 CSV-import, 7 Drift-repository).
- Drift schema unchanged (`schemaVersion` 1) — settings live in
  `shared_preferences`, so no migration was needed.

### Build information

| | |
|---|---|
| **Version** | 1.1.0 (build 2) |
| **Application ID** | `com.habitflow.habit_flow` |
| **Android** | minSdk 24 · targetSdk/compileSdk from the Flutter SDK defaults |
| **Permissions** | none beyond `POST_NOTIFICATIONS` (local notifications) |
| **Platform** | Android (offline) |

### Production status

- `flutter analyze`: expected **0 issues**; `flutter test`: **59/59** (CI
  verified on the release PR).
- Release APK/AAB artifacts: build locally with `flutter build apk --release`
  (signing setup unchanged from v1.0.0).

---

## v1.0.0 — 2026-07-31

### Features

#### Habits
- Create, edit, and delete habits with a validation-backed form.
- Optional **scheduled time of day** (e.g. "8:30 AM") or "Anytime".
- Optional **tag** to group habits — pick an existing one or create a new one
  inline.
- **Complete / undo** with a single tap; streaks are recomputed automatically
  from your completion history.
- **Search** habits by name or tag.

#### Goals
- Multi-day targets (1–3650 days) with a pickable start date.
- **Increment / decrement** day-by-day progress with a live progress bar.
- Goals **auto-complete** when they hit their target and can be reopened.

#### Statistics
- Four headline cards: total habits, completed today, best streak, and
  completions this week.
- **7-day completion bar chart.**

#### Tags
- Create, rename, and delete labels. Deleting a tag removes it from every
  habit that uses it (with a confirmation dialog).

#### Settings
- **Dark mode** toggle (system default, light, or dark).
- **CSV export** of all habits and goals via the system share sheet.

### Improvements
- Material 3 design with a seeded color scheme and full light + dark themes.
- All five tabs keep their state when you switch between them.
- Empty-state guidance on every list so the app is self-explanatory from the
  first launch.

### Bug fixes
- **Tag deletion now actually clears the tag from habits.** `Habit.copyWith`
  previously ignored `tag: null` (a null-merge kept the old value), so
  deleting a tag left it attached to habits. Fixed with an explicit
  "unset" sentinel so nullable fields can be cleared.
- **Stale `lastCompleted` after undoing a completion.** Toggling a habit back
  to incomplete no longer leaves yesterday's date on the card.
- **Release build failure on modern Android SDKs.** Upgraded `share_plus`
  from 7.x to 13.x and migrated to the new share API, resolving the Android
  AAR metadata check at compileSdk 36.

### Technical changes
- Rebuilt on a **clean / onion architecture**:
  `core` (theme, date utils, CSV) · `domain` (entities, use cases) ·
  `data` (Drift repositories, Riverpod providers) · `presentation` (Material 3 UI).
- **Offline-first persistence** with [Drift] (type-safe SQLite), WAL journal
  mode for durability, and a lazy, single shared connection.
- **State management** with [Riverpod] using a controller pattern —
  every mutation invalidates its list provider, so the UI always reflects the
  database.
- **Release signing** with a production keystore (with a documented debug-key
  fallback for fresh checkouts).
- **CI** (GitHub Actions): `pub get` → codegen → `flutter analyze` → tests on
  every push/PR.
- **Test suite:** 36 tests (11 date-utils, 6 entity, 10 use-case, 9 widget)
  against in-memory repository fakes.
- Full project documentation added (`PROJECT_DOCUMENTATION.md`).

### Build information
| | |
|---|---|
| **Version** | 1.0.0 (build 1) |
| **Application ID** | `com.habitflow.habit_flow` |
| **Flutter** | 3.44.8 (stable) |
| **Dart** | 3.12.2 |
| **Android** | minSdk 24 · targetSdk 36 · compileSdk 36 |
| **Signing** | Release keystore (`CN=HabitFlow`) |
| **Platform** | Android (offline, no network permissions) |

### APK size
**~58.6 MB** — `build/app/outputs/flutter-apk/app-release.apk`
(sideload / direct install).

### AAB size
**~56.6 MB** — `build/app/outputs/bundle/release/app-release.aab`
(Google Play Store upload; the AAB defers per-device compilation, so installed
size on device will be smaller).

### Production status
✅ **Production ready.**

- `flutter analyze`: **0 issues**
- `flutter test`: **36/36 passing**
- Release **APK and AAB build successfully**, signed with the production
  keystore (verified via `apksigner`).
- All data is **local-only** — the app declares no network permissions, so it
  is structurally incapable of sending data off-device.
- Signing credentials are gitignored and excluded from the repository.

#### Known limitations at this release
- Dark-mode preference is session-only (resets to system theme on restart).
- No reminders/notifications for scheduled habits yet.
- No backup/sync — CSV export is the way to get data off the device.
- English-only UI.

---

*See [PROJECT_DOCUMENTATION.md](./PROJECT_DOCUMENTATION.md) for architecture,
database schema, testing, and developer setup.*

[Drift]: https://drift.simonbinder.eu/
[Riverpod]: https://riverpod.dev/
