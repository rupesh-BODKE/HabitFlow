# HabitFlow — Project Documentation

> A production-ready, offline-first habit tracking application for Android.

HabitFlow helps you build routines: track daily habits, keep streaks, work
toward multi-day goals, and group everything with tags — all stored locally on
your device. No account, no network, no server. Your data never leaves your
phone.

| | |
|---|---|
| **Version** | 1.1.0+2 |
| **Platform** | Android (minSdk 24, target/compileSdk 36) |
| **Language** | Dart (Flutter) |
| **Package ID** | `com.habitflow.habit_flow` |
| **Architecture** | Clean / Onion (core · domain · data · presentation) |
| **License** | MIT (see [LICENSE](./LICENSE)) |

---

## 1. Project overview

HabitFlow is a local-first habit tracker. It answers three questions people
ask when building routines:

1. **Am I doing my daily habits?** — Complete a habit each day; the app tracks
   your current streak automatically.
2. **Am I making progress on bigger ambitions?** — Goals break long targets
   (e.g. *"write a novel"*) into a countable number of days, with a live
   progress bar.
3. **How am I doing overall?** — Statistics aggregate completions into
   headline numbers and a weekly chart.

Everything is persisted in a local SQLite database via [Drift], so the app
works fully offline and there is no backend to maintain or breach. Data export
to CSV is available from Settings for backup or analysis.

**Status:** feature-complete for v1.3.1. `flutter analyze` is clean and all
72 tests pass. Since v1.3.1 the release APK is built and attached to every
`v*` GitHub release automatically (see `.github/workflows/release.yml`).

## 2. Features implemented

- **Habits**
  - Create, edit, delete habits with a validation-backed form dialog.
  - Optional **scheduled time of day** (picked via `showTimePicker`) — displayed
    as "8:30 AM" or "Anytime".
  - Optional **tag** assigned from existing tags, or created inline from the
    form (creates the tag automatically if it doesn't exist yet).
  - **Complete / undo** with a single tap. The streak is recomputed from the
    completion history and a daily toggle keeps `lastCompleted` consistent.
  - **Search** filters by habit name or tag, with a clear button.
- **Goals**
  - Multi-day targets (1–3650 days) with an editable start date.
  - **Increment / decrement** day-by-day progress; the goal auto-completes
    when it reaches its target (marks `endDate`). The undo button (v1.1)
    reopens a finished goal — the use case existed since v1.0.0 but had no UI.
  - Linear progress bar plus `completed/target` and percent readout.
- **Statistics**
  - Four headline cards: total habits, completed today, best streak,
    completions this week.
  - A 7-day `fl_chart` bar chart of daily completions.
- **Tags**
  - Create, rename, delete tags. Renaming propagates the new name to every
    habit that used the old one (v1.1); deleting removes the tag from every
    habit that uses it (with a clear confirmation dialog). Duplicate names
    are rejected up front with an inline error.
- **Settings**
  - **Theme** choice (system, light, or dark) via a segmented control —
    **persisted** across restarts with `shared_preferences` (v1.1).
  - **Language** (v1.3): Auto / English / हिंदी segmented control, persisted
    across restarts; Auto follows the device locale. All UI strings live in
    ARB files (`lib/l10n/`) and resolve through the generated
    `AppLocalizations`.
  - **Daily reminders** toggle (v1.1): every habit with a scheduled time gets
    a daily local notification, scheduled with `flutter_local_notifications`
    on a dedicated channel using inexact alarms.
  - **CSV export** of all habits and goals via the system share sheet.
  - **CSV import** (v1.1): restore a backup via the system file picker
    (`file_selector`); additive merge, duplicates skipped by name, missing
    tags created, streaks recomputed.
  - About section with the version (single `appVersion` constant).
- **Foundation**
  - Material 3 theming, seeded color scheme, light + dark themes.
  - `flutter_localizations` + generated `AppLocalizations` (en, hi) for proper
    Material widgets and a translated UI.
  - Release signing with a production keystore.

## 3. Folder structure

```
habit_flow/
├── android/                     # Android host project
│   ├── app/build.gradle.kts     # Build config + release signing
│   └── app/src/main/AndroidManifest.xml
├── lib/
│   ├── main.dart                # Entry point; loads prefs, ProviderScope + runApp
│   ├── app.dart                 # MaterialApp: themes, localization, home shell
│   ├── core/                    # Cross-cutting, dependency-free code
│   │   ├── theme/
│   │   │   └── app_theme.dart             # Light/dark ThemeData
│   │   └── utils/
│   │       ├── app_info.dart              # appVersion constant (UI)
│   │       ├── date_utils.dart            # Date/streak helpers
│   │       ├── csv_export.dart            # CSV file + share
│   │       └── csv_import.dart            # CSV backup parser
│   ├── l10n/                    # ARB message catalogs + generated AppLocalizations
│   ├── domain/                  # Pure business rules (no Flutter imports)
│   │   ├── entities.dart        # Habit, Goal, Tag models + copyWith
│   │   └── use_cases.dart       # Use cases: toggle, streak, goal progress…
│   ├── data/                    # Persistence + wiring
│   │   ├── models/
│   │   │   ├── database.dart    # Drift schema + AppDatabase
│   │   │   └── database.g.dart  # Generated by build_runner (do not edit)
│   │   ├── repositories/
│   │   │   ├── habit_repository.dart   # Abstract + Drift impl
│   │   │   ├── goal_repository.dart    # Abstract + Drift impl
│   │   │   ├── tag_repository.dart     # Abstract + Drift impl
│   │   │   └── settings_repository.dart # Abstract + shared_preferences impl
│   │   ├── services/
│   │   │   ├── reminder_scheduler.dart    # Daily notifications (platform + no-op)
│   │   │   └── backup_import_service.dart # CSV merge into repositories
│   │   └── providers/           # Riverpod providers + controllers
│   │       ├── database_provider.dart
│   │       ├── habit_providers.dart
│   │       ├── goal_providers.dart
│   │       ├── tag_providers.dart
│   │       ├── settings_providers.dart   # prefs, themeMode, import controller
│   │       └── reminder_providers.dart   # scheduler + remindersEnabled
│   └── presentation/            # Material 3 UI, one folder per feature
│       ├── home_page.dart       # NavigationBar + IndexedStack shell
│       ├── habits/              # HabitsPage, HabitCard, HabitFormDialog
│       ├── goals/               # GoalsPage, GoalCard, GoalFormDialog
│       ├── statistics/          # StatisticsPage (cards + BarChart)
│       ├── tags/                # TagsPage
│       ├── settings/            # SettingsPage
│       └── widgets/             # Shared EmptyState
├── test/                        # 72 tests (see §13)
│   ├── helpers/fakes.dart       # In-memory repository + settings fakes
│   ├── date_utils_test.dart
│   ├── entities_test.dart
│   ├── use_cases_test.dart
│   ├── widget_test.dart
│   ├── csv_import_test.dart
│   └── drift_repositories_test.dart   # Real repositories vs in-memory SQLite
├── .github/workflows/ci.yml     # CI: pub get → build_runner → analyze → test
├── LICENSE                      # MIT license
├── CONTRIBUTING.md              # How to contribute (setup, conventions, PRs)
├── CHANGELOG.md                 # Version history (Keep a Changelog)
├── AI_CONTEXT.md                # Context for AI coding assistants
├── PROJECT_DOCUMENTATION.md     # This file
└── README.md                    # Quick-start documentation
```

Empty scaffolding directories (`lib/domain/entities/`, `lib/data/datasources/`,
etc.) exist from the initial template and contain no code.

## 4. Architecture explanation

HabitFlow follows a **clean / onion architecture**: dependencies point inward,
and each layer knows nothing about the layers above it.

```
┌────────────────────────────────────────────────────────┐
│  presentation/  (Flutter widgets, dialogs, navigation)  │
│        │  reads providers, calls controllers            │
├────────▼────────────────────────────────────────────────┤
│  data/  (Riverpod providers + controllers)              │
│        │  use cases                                    │
├────────▼────────────────────────────────────────────────┤
│  domain/  (entities + use cases — pure Dart)            │
│        │  repository interfaces                         │
├────────▼────────────────────────────────────────────────┤
│  data/  (Drift repositories → SQLite)                   │
└─────────────────────────────────────────────────────────┘
```

- **Domain** — `entities.dart` defines immutable `Habit`, `Goal` and `Tag`
  models with `copyWith`. `use_cases.dart` holds the business rules:
  `ToggleHabitCompletionUseCase` edits the completion-date set and recomputes
  the streak; `Increment/DecrementGoalProgressUseCase` advance progress and
  set/clear `endDate`. Domain code imports nothing from Flutter, which makes it
  trivially testable and keeps business logic decoupled from the UI.
- **Data** — abstract repository interfaces (`HabitRepository`, `GoalRepository`,
  `TagRepository`) define the storage contract; `Drift*Repository` classes are
  the only code that touches SQLite, mapping between database row classes
  (`HabitRow`) and domain entities. This is the seam where a remote backend
  could be added later without touching the domain.
- **Presentation** — each feature owns a page, a card widget, and a form
  dialog. Pages watch `FutureProvider`s for data and call controller methods
  for mutations. `HomePage` hosts all five tabs in an `IndexedStack`, so tab
  state (scroll position, search text) survives tab switches.

**Data flow for a mutation** (example: toggling a habit):

```
HabitCard.onToggle
  → habitControllerProvider.toggleCompletion(habit, day)
  → ToggleHabitCompletionUseCase(repository).call(...)   // business rule
  → DriftHabitRepository.updateHabit(...)                // write to SQLite
  → ref.invalidate(habitsProvider)                       // refresh UI
  → FutureProvider rebuilds → pages re-read the new list
```

This "controller invalidates provider" pattern keeps the UI in sync with a
single write path and no imperative state juggling.

## 5. Database schema

Drift (type-safe SQLite), `schemaVersion = 2`, WAL journal mode enabled on
open for durability and read/write concurrency. `AppDatabase` opens lazily —
the DB file is only created on the first query. Migration history starts at
v2: the `onUpgrade` ladder in `database.dart` handles v1 → v2 (see the
design note below).

### `habits`

| Column | Type | Constraints |
|---|---|---|
| `id` | INTEGER | PK, autoincrement |
| `name` | TEXT | NOT NULL, length 1–80 |
| `scheduled_time` | DATETIME | nullable — preferred time of day |
| `tag` | TEXT | nullable — tag name (soft reference to `tags.name`) |
| `streak_count` | INTEGER | NOT NULL, default 0 — write-through cache |
| `last_completed` | DATETIME | nullable — write-through cache |

### `habit_completions`

| Column | Type | Constraints |
|---|---|---|
| `id` | INTEGER | PK, autoincrement |
| `habit_id` | INTEGER | NOT NULL — soft reference to `habits.id` |
| `completed_day` | TEXT | NOT NULL, `yyyy-MM-dd` |

Unique index on (`habit_id`, `completed_day`) — one row per day, and the
index doubles as the per-habit lookup index (leftmost prefix).

### `goals`

| Column | Type | Constraints |
|---|---|---|
| `id` | INTEGER | PK, autoincrement |
| `title` | TEXT | NOT NULL, length 1–120 |
| `target_days` | INTEGER | NOT NULL, default 21 |
| `completed_days` | INTEGER | NOT NULL, default 0 |
| `start_date` | DATETIME | NOT NULL, default now |
| `end_date` | DATETIME | nullable — set when the goal is completed |

### `tags`

| Column | Type | Constraints |
|---|---|---|
| `id` | INTEGER | PK, autoincrement |
| `name` | TEXT | NOT NULL, unique, length 1–30 |

> **Design note (v2):** completion history was a pipe-separated
> `completion_dates` string on `habits` in v1; v2 normalizes it into the
> `habit_completions` child table (one `yyyy-MM-dd` row per day). The v1 → v2
> migration creates the table and backfills it from the legacy column with a
> recursive-CTE tokenizer (`backfillHabitCompletionsSql` in `database.dart`,
> covered by a migration test); the old column remains in upgraded databases
> but is unused. `streak_count` / `last_completed` survive as write-through
> caches — `DriftHabitRepository` recomputes both from the completions table
> on every read, so a streak older than yesterday always reads 0. The child
> table deliberately has **no foreign key**: `update().replace()` issues
> `REPLACE INTO`, which would fire an `ON DELETE CASCADE` and wipe the whole
> history on every habit update; the repository deletes completion rows
> explicitly instead.

## 6. State management

[Riverpod 2.x] (`flutter_riverpod`) is used throughout, with three provider
kinds:

| Provider | Purpose | Example |
|---|---|---|
| `Provider` | Singletons: DB connection, repositories, controllers | `databaseProvider`, `habitRepositoryProvider` |
| `FutureProvider` | Async lists that rebuild on invalidation | `habitsProvider`, `goalsProvider`, `tagsProvider` |
| `StateProvider` | Simple mutable UI state | `themeModeProvider` |

**The controller pattern** — each feature exposes a controller class
(`HabitController`, `GoalController`, `TagController`) that wraps the use
cases and calls `ref.invalidate(<listProvider>)` after every mutation. The
`FutureProvider` re-runs its query, and every widget watching it rebuilds with
fresh data. There is exactly one write path per feature, so optimistic
updates, rollbacks and cross-tab stale reads are avoided entirely.

**Lifecycle** — `databaseProvider` registers `ref.onDispose(db.close)`, so the
single SQLite connection is closed cleanly when the provider is disposed.

**Theme** — `themeModeProvider` is a `StateProvider<ThemeMode>` defaulting to
`ThemeMode.system`; `HabitFlowApp` watches it to switch `MaterialApp.themeMode`.

## 7. Dependencies and why they are used

### Runtime (`dependencies`)

| Package | Version | Why |
|---|---|---|
| `flutter_riverpod` | ^2.4.0 | State management: providers, controllers, `ref.invalidate` |
| `drift` | ^2.14.0 | Type-safe SQLite ORM; compile-time-checked tables and queries |
| `sqlite3_flutter_libs` | ^0.5.0 | Bundles a native SQLite library for Android so no system SQLite is required |
| `path_provider` | ^2.1.1 | Resolves app documents directory for the DB file |
| `path` | ^1.8.3 | Cross-platform path joining for the DB path |
| `intl` | any | Transitive requirement of `flutter_localizations` |
| `csv` | ^5.1.0 | Serializes the export rows to CSV text |
| `share_plus` | ^13.0.0 | Opens the system share sheet for the exported CSV |
| `fl_chart` | ^0.65.0 | Weekly completion bar chart |
| `flutter_localizations` | SDK | Material widgets localization delegates |

### Development (`dev_dependencies`)

| Package | Version | Why |
|---|---|---|
| `flutter_test` | SDK | Widget + unit test framework |
| `flutter_lints` | ^5.0.0 | Recommended lint rule set |
| `drift_dev` | ^2.14.0 | Generates `database.g.dart` from the table definitions |
| `build_runner` | ^2.4.7 | Runs the Drift code generator |

> **Note on `share_plus`:** the app originally shipped with `share_plus ^7.x`,
> which compiled against SDK 33 and failed the Android AAR metadata check at
> compileSdk 36. Upgrading to `^13.0.0` and migrating to the
> `SharePlus.instance.share(ShareParams(...))` API resolved the build. Keep
> this plugin recent — it tracks Android SDK changes aggressively.

## 8. Build & run instructions

### Prerequisites

- Flutter **3.19+** (developed and verified on 3.44.8 / Dart 3.12.2).
- Android toolchain (SDK 36 recommended; minSdk 24).
- A device, emulator, or the ability to build an APK.

### Run on a device / emulator

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # regenerate Drift code
flutter run
```

### Release build

```bash
flutter build apk --release        # → build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release  # → build/app/outputs/bundle/release/app-release.aab
```

> The APK is for sideloading; the AAB is what you upload to Google Play.

## 9. APK & AAB output locations

| Artifact | Path | Size (v1.0.0) |
|---|---|---|
| Release APK | `build/app/outputs/flutter-apk/app-release.apk` | ~58.6 MB |
| Release AAB | `build/app/outputs/bundle/release/app-release.aab` | ~56.6 MB |

Both are signed with the production keystore (`CN=HabitFlow`).

## 10. Production configuration

### Release signing

- Credentials live in `android/key.properties` (gitignored):
  ```properties
  storePassword=…
  keyPassword=…
  keyAlias=…
  storeFile=habitflow-release.jks
  ```
- The keystore file `android/habitflow-release.jks` is **also gitignored** and
  must never be committed. Back it up offline — losing it means you can never
  update the app on the Play Store.
- `android/app/build.gradle.kts` reads `key.properties`; **when the file is
  absent, release builds fall back to the debug key** so `flutter run
  --release` works on a fresh checkout. This means an unsigned (debug-key)
  build is possible — always verify the certificate before publishing.

### App identity

- `applicationId` / `namespace`: `com.habitflow.habit_flow`
- App label: `HabitFlow` (AndroidManifest `android:label`)
- `minSdk = 24`, `targetSdk`/`compileSdk` from the Flutter SDK defaults (36)
- `versionCode` / `versionName` from `pubspec.yaml` (`1.1.0+2`)

### Data durability

- `PRAGMA journal_mode=WAL` is applied on every open (`database.dart`
  `beforeOpen`), protecting writes against process death and improving
  read/write concurrency.

### CI

`.github/workflows/ci.yml` runs on push to `main` and on PRs:
`flutter pub get` → `build_runner build` → `flutter analyze` → `flutter test`.

## 11. Security review

**Threat model:** a fully offline, single-user app. There is no account, no
network I/O, and no third-party analytics or crash-reporting SDK. The main
assets are the user's habit data and the release signing key.

- ✅ **No network permissions.** The Android manifest declares no
  `<uses-permission android:name="android.permission.INTERNET"/>` (the only
  declared permission is `POST_NOTIFICATIONS`, added in v1.1 for local habit
  reminders — it grants no network access), so the app cannot reach the
  network — it is *structurally* unable to exfiltrate data. (The only
  `<queries>` entry is Flutter's standard `PROCESS_TEXT` declaration for text
  handling.)
- ✅ **No sensitive permissions** requested (contacts, location, storage, etc.).
  CSV import uses the Storage Access Framework (`file_selector`), which needs
  no storage permission. The database lives in the app-private documents
  directory.
- ✅ **Signing key protected** — `key.properties` and the `.jks` keystore are
  gitignored (`android/.gitignore`); verified untracked in `git ls-files`.
- ✅ **Minimal dependency surface** — 14 runtime packages, all well-maintained
  and pinned to major versions.
- ✅ **No logs of user data.** No analytics, no crash logs shipped off-device.
- ⚠️ **Local database is not encrypted at rest.** If the device is rooted or
  the app-private storage is accessed, SQLite contents are readable. For a
  personal habit tracker this is an acceptable trade-off; SQLCipher via Drift
  would address it if the threat model changes.
- ⚠️ **`flutter build apk` requires passing the keystore**, which lives outside
  version control — the machine used to sign must keep `key.properties` and
  the `.jks` in sync and backed up.

## 12. Performance optimizations

- **Lazy database connection** (`LazyDatabase`) — no file I/O until the first
  query, keeping app startup cheap.
- **Single shared connection** (`databaseProvider`) with `ref.onDispose`
  cleanup — no connection churn per widget.
- **WAL journal mode** — concurrent reads while writing, faster commits.
- **`ListView.builder`** everywhere lists are rendered, so only visible rows
  are built (also `shrinkWrap` + `NeverScrollableScrollPhysics` for the
  nested stats grid).
- **`IndexedStack` shell** — offstage tabs keep their state and avoid rebuild
  cost on every tab switch.
- **Immutable domain models + `const` widgets** — most presentation widgets are
  `const`-constructible; rebuilds are cheap and diffed by the framework.
- **`growable: false` lists** in repository mapping and statistics reduce
  allocation.
- **O(1) weekly aggregation** — the chart folds over a fixed 7-day window.
- **No reactive fan-out** — mutations invalidate only the affected list
  provider; dependent providers re-query a single small table.

## 13. Testing summary

**72 tests, all passing** (`flutter test`). `flutter analyze` reports no issues.

| Suite | File | Count | Covers |
|---|---|---|---|
| Date utils | `test/date_utils_test.dart` | 14 | `dateOnly`, `isSameDay`, date encode/decode, `computeStreak` (gaps, duplicates, today-relative staleness), `lastNDays`, `formatTime`, `formatFullDate`, `formatMonth` |
| Entities | `test/entities_test.dart` | 7 | Model invariants, `isCompletedOn`, `Goal.progress`/`isComplete`/`daysRemaining`, `copyWith` incl. clearing nullable fields (Habit + Goal sentinels) |
| Use cases | `test/use_cases_test.dart` | 13 | Toggle/untoggle completions, streak recomputation, backfill set/clear, goal increment/decrement, completion & reopen, tag add/rename/delete incl. rename propagation to habits |
| Widget | `test/widget_test.dart` | 19 | Empty state, add/validate habit, toggle completion, delete habit, add & progress a goal, goal undo (+ disabled at zero), stats chart + range switching, backfill dialog, delete-tag-clears-habits, rename-tag-updates-habits, duplicate-tag error, persisted theme choice, dark-on-launch, reminders toggle, import/export tiles, language switch to Hindi |
| CSV import | `test/csv_import_test.dart` | 8 | Export-format parsing (quoted fields, streak recompute, clamping), additive merge, duplicate skipping, tag auto-creation, error cases |
| Drift repositories | `test/drift_repositories_test.dart` | 11 | Real repositories against `NativeDatabase.memory()`: sequential id assignment (the explicit-id-0 regression), completion round trips / diff sync / dedup, stale-streak recomputation, nullable clearing, delete, **v1→v2 migration backfill** |

**Test infrastructure:**

- `test/helpers/fakes.dart` — in-memory `FakeHabitRepository`,
  `FakeGoalRepository`, `FakeTagRepository` and `FakeSettingsRepository`
  implementing the repository interfaces, so tests run without a real database
  or preferences store.
- Widget tests build the real `HabitFlowApp` inside a `ProviderScope` that
  overrides the repository, settings and reminder-scheduler providers with
  fakes / `NoOpReminderScheduler` — full end-to-end UI flows against
  in-memory storage, with no platform-plugin calls.
- `test/drift_repositories_test.dart` is the only suite that touches real
  SQL; fakes re-assign ids themselves and cannot catch SQL-level mistakes.

**Known test-writing pitfalls** (for future contributors):

- `IndexedStack` keeps offstage tabs in the tree, but **offstage children are
  excluded from `find`**, so scope finders to the `NavigationBar` when tapping
  tabs (see `goToTab` helper).
- Lazy `ListView`s don't build below-fold children in a small test viewport —
  use `tester.dragUntilVisible` (see the stats chart test).

## 14. Known limitations

1. **No cloud backup or sync.** Data lives solely on-device; CSV export/import
   (v1.1) is the manual round trip. A device wipe loses everything unless a
   backup was exported.
2. **Local database is not encrypted** (see §11).
3. **Date/time formatting is not locale-aware.** The manual formatters in
   `date_utils.dart` (chart labels, scheduled times) always render English
   abbreviations even when the UI language is Hindi. Migrating to
   `intl`-based, locale-aware formatting is a v1.4 item.
4. **No goal history chart** — goals track counts and progress, not a calendar
   of which days were worked.
5. **Reminders are inexact.** Scheduled with
   `AndroidScheduleMode.inexactAllowWhileIdle`, so a daily nudge can arrive a
   few minutes late (the trade-off: no `SCHEDULE_EXACT_ALARM` permission).
6. **The backfill window is 21 days.** Older missed days can only be restored
   via CSV import; the completions table itself has no window.
7. **No home-screen widgets or app shortcuts yet** — both need platform-plugin
   work that CI cannot runtime-verify (v1.4 candidates).

Fixed in earlier releases: the English-only UI (v1.3 localization), the
`Goal.copyWith` sentinel gap (v1.3), the denormalized `completion_dates`
column and the missing migration history (v2 `habit_completions` table), and
the lack of streak recovery (v1.2 backfill dialog + today-relative streaks).

## 15. Future roadmap

Planned, in rough priority order:

- **v1.1 — ✅ shipped 2026-12-04**
  - Persist dark-mode preference — done via `shared_preferences`
    (`SettingsRepository`), no schema change needed.
  - Habit reminders via `flutter_local_notifications` — done (daily,
    inexact, per-habit scheduled time; `ReminderScheduler`).
  - CSV import to restore backups — done (`parseHabitFlowCsv` +
    `BackupImportService`, additive merge).
- **v1.2 — ✅ shipped 2026-12-04**
  - Normalize `completion_dates` into a `habit_completions` table with a Drift
    schema migration — done (`schemaVersion` 1 → 2; recursive-CTE backfill,
    migration test, no-FK design note).
  - Longer-range charts (monthly/yearly trends) in Statistics — done (Week /
    Month / Year segmented range selector).
  - Streak recovery / backfill for missed days — done ("Backfill days" dialog
    per habit + today-relative streak computation).
- **v1.3 — ✅ shipped 2026-12-04**
  - Localization (i18n) — done: English + हिंदी ARB catalogs, generated
    `AppLocalizations`, persisted Auto/English/हिंदी selector in Settings.
    Locale-aware *formatting* (dates/times) moved to v1.4.
  - `Goal.copyWith` sentinel so `endDate` can be cleared (known-limitation
    cleanup).
- **v1.4+**
  - Encrypted storage (SQLCipher) for a higher security posture.
  - Optional cloud backup/sync for cross-device continuity.
  - Locale-aware date/time formatting (`intl`).
  - Home-screen widgets and app shortcuts.

## 16. Changelog

### v1.3.1 — 2026-12-04

- **ci(release):** new `release.yml` workflow — on any `v*` tag push it
  builds the release APK and attaches it to the matching GitHub release
  (creating the release if needed). Signs with `APK_KEYSTORE_BASE64` /
  `APK_STORE_PASSWORD` / `APK_KEY_PASSWORD` / `APK_KEY_ALIAS` secrets when
  configured; falls back to the debug key otherwise. Build log is uploaded
  as an artifact on failure.
- **ci:** the `Build debug APK` job now uploads `app-debug.apk` as the
  `habitflow-debug-apk` artifact (14-day retention), so CI-built APKs are
  downloadable instead of dying with the runner.
- **build:** version 1.3.1+5. No app-code changes.

### v1.3.0 — 2026-12-04

- **feat(l10n):** English + हिंदी localization — `lib/l10n/app_en.arb` /
  `app_hi.arb` (120 messages each), generated `AppLocalizations` via
  `flutter gen-l10n` (`l10n.yaml`), Settings language selector (Auto /
  English / हिंदी) persisted with `shared_preferences` and applied through
  `MaterialApp.locale`. Every user-facing string in the app now resolves
  through `AppLocalizations`; widget tests keep asserting the English
  strings (the test locale is `en`).
- **feat(entities):** `Goal.copyWith` uses the `_unset` sentinel (the
  `Habit` pattern), so `endDate` can be cleared with an explicit null.
- **ci:** `flutter gen-l10n` runs before analyze/test and in the APK build;
  new **Build debug APK** job verifies the Android build end to end; the
  Codegen workflow now regenerates localization files too.
- **build:** version 1.3.0+4. Test suite 70 → 72.

### v1.2.0 — 2026-12-04

- **feat(db):** `habit_completions` child table (`habit_id`,
  `completed_day` `yyyy-MM-dd`, unique index) replaces the pipe-separated
  `completion_dates` column. First Drift migration (`schemaVersion` 1 → 2):
  `onUpgrade` creates the table and backfills via a recursive-CTE tokenizer;
  the legacy column stays but is unused. No foreign key by design —
  `REPLACE INTO` would cascade away history; the repository deletes rows
  explicitly.
- **feat(stats):** Week / Month / Year chart range selector (7 daily bars,
  30 daily bars, 12 monthly bars).
- **feat(habits):** "Backfill days" dialog — 21-day chip window seeded with
  the habit's full history, exact-set save via
  `SetHabitCompletionDaysUseCase`.
- **fix(streaks):** `computeStreak` is today-relative (a chain older than
  yesterday reads 0) and the repository recomputes `streakCount` /
  `lastCompleted` from the completions table on every read — no stale streaks.
- **fix(db):** deterministic habit ordering (sorted by id); habit deletion
  removes completion rows in a transaction.
- **build:** version 1.2.0+3; Codegen workflow regenerates `database.g.dart`
  on CI. Test suite 59 → 70.

### v1.1.0 — 2026-12-04

- **feat:** persisted settings — `SettingsRepository` (shared_preferences),
  `themeModeProvider` as a persisted `Notifier`, System/Light/Dark segmented
  control in Settings.
- **feat:** daily habit reminders — `PlatformReminderScheduler`
  (`flutter_local_notifications`, inexact daily `zonedSchedule` with
  `matchDateTimeComponents: time`), `RemindersNotifier`, re-sync on launch /
  habit mutation / toggle, `POST_NOTIFICATIONS` permission.
- **feat:** CSV import — `parseHabitFlowCsv` + `BackupImportService`
  (additive, case-insensitive merge, tag auto-creation, streak recompute)
  behind a `file_selector` system picker in Settings.
- **fix:** Drift inserts no longer pass an explicit `id: 0` — on a real
  device the second habit/goal insert used to fail with a primary-key
  violation. Guarded by new `test/drift_repositories_test.dart` (real
  repositories against in-memory SQLite).
- **fix:** tag renames propagate to habits (`RenameTagUseCase` now takes the
  habit repository).
- **fix:** goal undo/reopen exposed in `GoalCard` (use case existed but was
  unreachable).
- **fix:** duplicate tag names get an inline error instead of an unhandled
  constraint crash; CSV export awaits provider futures instead of racing the
  loader.
- **build:** version 1.1.0+2; new deps `shared_preferences`,
  `flutter_local_notifications`, `timezone`, `flutter_timezone`,
  `file_selector`. Test suite 36 → 59.

### v1.0.0 — 2026-07-31

- `d0c78f3` **fix:** allow `Habit.copyWith` to clear nullable fields — replaced
  the `?? this.field` merge with an `_unset` sentinel so `copyWith(tag: null)`
  truly clears a tag (or `lastCompleted`). Deleting a tag now removes it from
  habits; untoggling a habit no longer leaves a stale `lastCompleted`. Adds a
  widget test covering tag deletion.
- `4ee05b9` **build:** upgrade `share_plus` `^7.x → ^13.0.0` and migrate to the
  `SharePlus.instance.share(ShareParams(...))` API, fixing the Android AAR
  metadata check at compileSdk 36.
- `f27ec83` **test:** add unit and widget suites (35 tests passing).
- `36076b0` **feat:** rebuild the app on a clean architecture — domain entities
  + use cases, Drift/SQLite repositories, Riverpod providers/controllers,
  Material 3 UI with Habits / Goals / Stats / Tags / Settings tabs, CSV export,
  dark mode, WAL durability, release signing, README, and CI.
- `5b06cce` **chore:** scaffold the Flutter Android project with resolved
  dependencies.

## 17. Troubleshooting guide

| Symptom | Likely cause | Fix |
|---|---|---|
| `dart:core` error or missing table classes (`Habits`, `AppDatabase`) | Drift codegen is stale or absent | Run `dart run build_runner build --delete-conflicting-outputs` |
| Release build fails with *checkReleaseAarMetadata* | A plugin compiled against an older `compileSdk` | Upgrade the offending plugin (see the `share_plus` note in §7) |
| APK installs but is "debug-signed" | `android/key.properties` missing | Re-create it from the README §release-signing and re-sign |
| App starts fresh every launch (data lost) | Uninstall/reinstall clears app-private storage | Data is stored in the app documents dir; it is *not* deleted by `flutter run`, only by uninstall or device wipe. Use Settings → Export (CSV) as a backup |
| Widget test can't find a widget on another tab | `IndexedStack` offstage children are excluded from finders | Scope the finder to the `NavigationBar`, or `goToTab` first (see `test/widget_test.dart`) |
| Widget test can't find a below-fold list item | Lazy `ListView` doesn't build offscreen children | Use `tester.dragUntilVisible` |
| `sqlite3` native library load error on device | `sqlite3_flutter_libs` missing/out of date | Ensure it's in `dependencies` and rebuild; keep it current with the SDK |
| Windows toolchain: `flutter`/`dart` "not found" | Puro's unix wrappers are broken on this machine | Use the shims at `C:\Users\91703\bin\flutter` / `C:\Users\91703\bin\dart` |

## 18. Developer setup instructions

### Fresh checkout

```bash
git clone <repository-url> habit_flow
cd habit_flow

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run          # launch on a connected device/emulator
```

### Code generation

`database.g.dart` is generated from `lib/data/models/database.dart` and is
committed. Regenerate after changing any Drift table:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Without a local Dart toolchain, use the **Codegen** GitHub workflow instead —
it runs build_runner *and* `flutter gen-l10n` on CI and commits the
regenerated files back to the dispatched branch
(`gh workflow run codegen.yml --ref <branch>`).

### Localization conventions

- User-facing strings live in `lib/l10n/app_en.arb` (the template — it also
  carries the placeholder metadata) and are translated in
  `lib/l10n/app_hi.arb`. Never hardcode UI text in widgets.
- In widgets: `final l10n = AppLocalizations.of(context)!;` then
  `l10n.someKey` / `l10n.someKey(arg)` for placeholders.
- After editing an ARB file run `flutter gen-l10n` (or dispatch the Codegen
  workflow); the generated `lib/l10n/app_localizations*.dart` files are
  committed, same convention as `database.g.dart`.
- Adding a language: copy `app_en.arb` to `app_<locale>.arb`, translate, and
  it is picked up automatically (`supportedLocales` is generated). Adding a
  *selector option* requires touching `AppLanguage` in
  `settings_providers.dart` and the locale mapping in `app.dart`.

### Repository conventions

- **Architecture:** domain code must not import Flutter. Presentation depends
  on data and domain; data depends on domain.
- **Mutations** go through a controller in `data/providers/*` that calls a use
  case and then `ref.invalidate(<listProvider>)`.
- **Nullable clearing:** use the `_unset` sentinel pattern in `copyWith` when a
  nullable field must be settable to `null` (see `Habit.copyWith`).
- **Tests:** business logic tests use the in-memory fakes in
  `test/helpers/fakes.dart`; UI flows use the overridden-`ProviderScope` helper
  `buildApp()` in `test/widget_test.dart`.
- **Formatting:** `flutter_lints` (recommended set). Keep the analyzer at zero
  issues and all tests green before committing.

### Committing

The project objective is to commit progress after every successful stage so
completed work is never lost. Suggested message style follows the existing
history: `feat:` / `fix:` / `build:` / `test:` / `chore:` prefixes, with a
short description and, for non-trivial changes, a body explaining the *why*.

---

*HabitFlow — an offline-first habit tracker. Your data stays on this device.*

[Drift]: https://drift.simonbinder.eu/
[Riverpod 2.x]: https://riverpod.dev/
