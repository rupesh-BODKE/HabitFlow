# Release Notes — v1.0.0

> HabitFlow — an offline-first habit tracker for Android. Your data stays on
> this device.

---

## Features

### Habits
- Create, edit, and delete habits with a validation-backed form.
- Optional **scheduled time of day** (e.g. "8:30 AM") or "Anytime".
- Optional **tag** to group habits — pick an existing one or create a new one
  inline.
- **Complete / undo** with a single tap; streaks are recomputed automatically
  from your completion history.
- **Search** habits by name or tag.

### Goals
- Multi-day targets (1–3650 days) with a pickable start date.
- **Increment / decrement** day-by-day progress with a live progress bar.
- Goals **auto-complete** when they hit their target and can be reopened.

### Statistics
- Four headline cards: total habits, completed today, best streak, and
  completions this week.
- **7-day completion bar chart.**

### Tags
- Create, rename, and delete labels. Deleting a tag removes it from every
  habit that uses it (with a confirmation dialog).

### Settings
- **Dark mode** toggle (system default, light, or dark).
- **CSV export** of all habits and goals via the system share sheet.

## Improvements
- Material 3 design with a seeded color scheme and full light + dark themes.
- All five tabs keep their state when you switch between them.
- Empty-state guidance on every list so the app is self-explanatory from the
  first launch.

## Bug Fixes
- **Tag deletion now actually clears the tag from habits.** `Habit.copyWith`
  previously ignored `tag: null` (a null-merge kept the old value), so
  deleting a tag left it attached to habits. Fixed with an explicit
  "unset" sentinel so nullable fields can be cleared.
- **Stale `lastCompleted` after undoing a completion.** Toggling a habit back
  to incomplete no longer leaves yesterday's date on the card.
- **Release build failure on modern Android SDKs.** Upgraded `share_plus`
  from 7.x to 13.x and migrated to the new share API, resolving the Android
  AAR metadata check at compileSdk 36.

## Technical Changes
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

## Build Information
| | |
|---|---|
| **Version** | 1.0.0 (build 1) |
| **Application ID** | `com.habitflow.habit_flow` |
| **Flutter** | 3.44.8 (stable) |
| **Dart** | 3.12.2 |
| **Android** | minSdk 24 · targetSdk 36 · compileSdk 36 |
| **Signing** | Release keystore (`CN=HabitFlow`) |
| **Platform** | Android (offline, no network permissions) |

## APK Size
**~58.6 MB** — `build/app/outputs/flutter-apk/app-release.apk`
(sideload / direct install).

## AAB Size
**~56.6 MB** — `build/app/outputs/bundle/release/app-release.aab`
(Google Play Store upload; the AAB defers per-device compilation, so installed
size on device will be smaller).

## Production Status
✅ **Production ready.**

- `flutter analyze`: **0 issues**
- `flutter test`: **36/36 passing**
- Release **APK and AAB build successfully**, signed with the production
  keystore (verified via `apksigner`).
- All data is **local-only** — the app declares no network permissions, so it
  is structurally incapable of sending data off-device.
- Signing credentials are gitignored and excluded from the repository.

### Known limitations at this release
- Dark-mode preference is session-only (resets to system theme on restart).
- No reminders/notifications for scheduled habits yet.
- No backup/sync — CSV export is the way to get data off the device.
- English-only UI.

---

*See [PROJECT_DOCUMENTATION.md](./PROJECT_DOCUMENTATION.md) for architecture,
database schema, testing, and developer setup.*

[Drift]: https://drift.simonbinder.eu/
[Riverpod]: https://riverpod.dev/
