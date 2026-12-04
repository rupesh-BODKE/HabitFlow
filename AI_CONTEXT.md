# AI Context — HabitFlow

This file gives an AI coding assistant everything it needs to work on this
repository efficiently and *correctly*, without re-deriving the architecture.
Read it before touching code. It is intentionally short — for full depth see
[PROJECT_DOCUMENTATION.md](./PROJECT_DOCUMENTATION.md).

## What this project is

HabitFlow is an **offline-first Android habit tracker** built with Flutter.
Habits, goals, and tags are persisted in a local SQLite database (Drift);
user settings (theme mode, reminders flag) live in `shared_preferences`. The
app declares **no network permissions** — it is structurally offline. v1.1.0
is feature-complete: `flutter analyze` is clean and all 59 tests pass.

## Quick commands

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # after editing Drift tables
flutter analyze
flutter test
flutter run
```

- `lib/data/models/database.g.dart` is **generated** — never edit it; it is
  regenerated from `database.dart` by build_runner and is committed.
- On this Windows machine, `flutter`/`dart` may need the shims at
  `C:\Users\91703\bin\flutter` / `C:\Users\91703\bin\dart` if the path is not
  configured.

## Architecture

Clean / onion, dependencies point inward. Four folders in `lib/`:

```
core/          No-Flutter-dependency helpers: theme, date utils, CSV export,
               CSV import parser, app version, settings-independent widgets.
domain/        Pure Dart. entities.dart (immutable Habit/Goal/Tag + copyWith)
               and use_cases.dart (business rules). MUST NOT import Flutter.
data/          models/database.dart (Drift schema), repositories/ (abstract
               interface + Drift* impl + SettingsRepository), services/
               (ReminderScheduler, BackupImportService), providers/ (Riverpod
               providers + controllers).
presentation/  Material 3 UI. home_page.dart is the IndexedStack shell; one
               folder per feature (habits, goals, statistics, tags, settings).
```

### Data flow (the pattern to follow)

```
Widget action
  → ref.read(<feature>ControllerProvider).method(...)
  → <UseCase>(repository).call(...)      // business rule in domain/
  → Drift*Repository.updateX(...)        // write to SQLite
  → ref.invalidate(<feature>sProvider)   // FutureProvider re-queries
  → every watcher rebuilds with fresh data
```

**Conventions that matter:**

1. **Mutations always go through a controller** (`data/providers/*.dart`)
   that calls a use case then `ref.invalidate(<listProvider>)`. Never write to
   the repository directly from a widget. There is exactly one write path per
   feature — keep it that way.
2. **Nullable clearing needs the `_unset` sentinel.** `Habit.copyWith` uses a
   `static const Object _unset` default so `copyWith(tag: null)` truly clears
   a field. A plain `?? this.field` merge silently ignores `null` — this was
   an actual bug (deleting a tag left it on habits). Copy this pattern for any
   new nullable field.
3. **Domain purity.** `lib/domain/` imports only `core/utils/date_utils.dart`
   and the repository interfaces. Adding a Flutter import there breaks the
   architecture and the tests.
4. **Completion dates are denormalized** as a pipe-separated ISO-8601 string
   in one column (`encodeDates`/`decodeDates` in `core/utils/date_utils.dart`).
   Fine at personal scale; a child table is the roadmap v1.2 change.
5. **Streak semantics:** computed from the *sorted unique* completion dates,
   counting consecutive calendar days ending at the most recent completion.
   `computeStreak` in `core/utils/date_utils.dart`.
6. **Never pass an explicit id on Drift inserts.** `DriftHabitRepository` /
   `DriftGoalRepository` omit the id column (`Value.absent()`) on insert so
   SQLite assigns the rowid. Passing `Value(0)` stores rowid 0 and every
   later insert fails the primary key — this shipped broken in v1.0.0 because
   the in-memory fakes re-assign ids themselves. `test/drift_repositories_test.dart`
   runs the real repositories against `NativeDatabase.memory()`; keep it that
   way for any new repository.
7. **Settings are not in Drift.** Theme mode and the reminders flag persist in
   `shared_preferences` via `SettingsRepository` (`data/repositories/`).
   `main()` loads `SharedPreferences.getInstance()` before `runApp` and
   overrides `sharedPreferencesProvider`; tests override
   `settingsRepositoryProvider` with `FakeSettingsRepository` instead.
8. **Reminder sync is best-effort.** `syncScheduledReminders` (and every
   `PlatformReminderScheduler` entry point) swallows and logs errors, and
   no-ops off Android — widget tests must never touch the notifications
   plugin. Re-sync hooks: HomePage launch, habit add/update/delete, and the
   reminders toggle.

## Database schema (Drift, schemaVersion = 1, WAL)

| Table | Columns |
|---|---|
| `habits` | `id`, `name` (1–80), `scheduled_time?`, `tag?` (name, soft ref), `streak_count`, `last_completed?`, `completion_dates` (text) |
| `goals` | `id`, `title` (1–120), `target_days` (default 21), `completed_days`, `start_date`, `end_date?` |
| `tags` | `id`, `name` (unique, 1–30) |

Notes: `schemaVersion` is 1 — the first schema change (v1.2's completion
child table) exercises the Drift migration path for the first time (follow the
`migration`/`beforeOpen` pattern already in `database.dart`). Tags are a
**soft reference** by name; deleting a tag is handled in the UI by nulling it
on every habit, and renaming one is handled in `RenameTagUseCase` by
rewriting the old name on every habit.

## Providers cheat-sheet

| Provider | Kind | Invalidation target |
|---|---|---|
| `databaseProvider` | `Provider` | — (closes DB on dispose) |
| `habitRepositoryProvider` / `goalRepositoryProvider` / `tagRepositoryProvider` | `Provider` | — |
| `sharedPreferencesProvider` | `Provider` | overridden in `main()` (tests override the settings repo instead) |
| `settingsRepositoryProvider` | `Provider` | — (`PrefsSettingsRepository`) |
| `habitsProvider` / `goalsProvider` / `tagsProvider` | `FutureProvider` | invalidated by the controller |
| `habitControllerProvider` / `goalControllerProvider` / `tagControllerProvider` / `settingsControllerProvider` | `Provider` | invalidates its list |
| `themeModeProvider` | `NotifierProvider` | persisted via `SettingsRepository` |
| `remindersEnabledProvider` | `NotifierProvider` | persisted; triggers reminder re-sync |
| `reminderSchedulerProvider` | `Provider` | `PlatformReminderScheduler`; tests override with `NoOpReminderScheduler` |

## Testing

59 tests, six files:

- `test/date_utils_test.dart` (11) — date/streak/format helpers.
- `test/entities_test.dart` (6) — model invariants + copyWith.
- `test/use_cases_test.dart` (11) — business rules on in-memory fakes.
- `test/widget_test.dart` (16) — full app flows via `buildApp()`, which wraps
  `HabitFlowApp` in a `ProviderScope` overriding the repository, settings and
  reminder-scheduler providers with fakes / `NoOpReminderScheduler`
  (`test/helpers/fakes.dart`).
- `test/csv_import_test.dart` (8) — backup parsing + merge behaviour.
- `test/drift_repositories_test.dart` (7) — the **real** Drift repositories
  against `NativeDatabase.memory()`; catches SQL-level bugs (e.g. the
  explicit-id-0 insert bug) that fakes structurally cannot.

**Widget-test pitfalls that have cost time before:**

- `IndexedStack` keeps offstage tabs in the tree but **offstage children are
  excluded from `find`** — tap tabs via `find.descendant(of:
  find.byType(NavigationBar), ...)` (the `goToTab` helper).
- Lazy `ListView`s don't build below-fold children in a 600px test viewport —
  use `tester.dragUntilVisible` (see the statistics chart test).

## Likely touch-points by feature

| Change | Files |
|---|---|
| Habit behavior/validation | `domain/entities.dart`, `domain/use_cases.dart`, `data/models/database.dart`, `presentation/habits/habit_form_dialog.dart` |
| Goal behavior | `domain/use_cases.dart`, `presentation/goals/goal_card.dart` |
| New tab / UI surface | `presentation/home_page.dart` (+ new folder under `presentation/`) |
| Theme | `core/theme/app_theme.dart` |
| Export / import format | `core/utils/csv_export.dart`, `core/utils/csv_import.dart`, `data/services/backup_import_service.dart` |
| Reminder behavior | `data/services/reminder_scheduler.dart`, `data/providers/reminder_providers.dart`, `android/app/src/main/AndroidManifest.xml` |
| New persisted setting | a key + getter/setter on `data/repositories/settings_repository.dart` (+ `FakeSettingsRepository` in tests) |
| App version shown in UI | `core/utils/app_info.dart` + `pubspec.yaml` (keep both in sync) |

## Things to be careful about

- **Don't** bypass controllers, edit generated code, or import Flutter into
  `domain/`.
- **Don't** remove the `_unset` sentinel pattern when touching `copyWith`.
- **Don't** pass an explicit `id` on Drift inserts (see convention 6) and
  **don't** let the notifications plugin run off Android — every scheduler
  entry point must keep its platform guard so widget tests stay green.
- **Don't** re-add machine-specific files (`.flutter_setup.sh`, `.env*`) to
  the repo — they're gitignored for a reason.
- **Do** keep `flutter analyze` at zero issues and all tests green before
  finishing any change.
- The project commits after every successful stage (`feat:`/`fix:`/`build:`/
  `test:`/`chore:`/`docs:` prefixes).
