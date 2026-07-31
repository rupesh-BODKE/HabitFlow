# AI Context — HabitFlow

This file gives an AI coding assistant everything it needs to work on this
repository efficiently and *correctly*, without re-deriving the architecture.
Read it before touching code. It is intentionally short — for full depth see
[PROJECT_DOCUMENTATION.md](./PROJECT_DOCUMENTATION.md).

## What this project is

HabitFlow is an **offline-first Android habit tracker** built with Flutter.
Habits, goals, and tags are persisted in a local SQLite database (Drift). The
app declares **no network permissions** — it is structurally offline. v1.0.0
is feature-complete: `flutter analyze` is clean and all 36 tests pass.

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
               settings providers.
domain/        Pure Dart. entities.dart (immutable Habit/Goal/Tag + copyWith)
               and use_cases.dart (business rules). MUST NOT import Flutter.
data/          models/database.dart (Drift schema), repositories/ (abstract
               interface + Drift* impl), providers/ (Riverpod providers +
               controllers).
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

## Database schema (Drift, schemaVersion = 1, WAL)

| Table | Columns |
|---|---|
| `habits` | `id`, `name` (1–80), `scheduled_time?`, `tag?` (name, soft ref), `streak_count`, `last_completed?`, `completion_dates` (text) |
| `goals` | `id`, `title` (1–120), `target_days` (default 21), `completed_days`, `start_date`, `end_date?` |
| `tags` | `id`, `name` (unique, 1–30) |

Notes: `schemaVersion` is 1 — the first schema change exercises the Drift
migration path for the first time (follow the `migration`/`beforeOpen` pattern
already in `database.dart`). Tags are a **soft reference** by name; deleting a
tag is handled in the UI by nulling it on every habit.

## Providers cheat-sheet

| Provider | Kind | Invalidation target |
|---|---|---|
| `databaseProvider` | `Provider` | — (closes DB on dispose) |
| `habitRepositoryProvider` / `goalRepositoryProvider` / `tagRepositoryProvider` | `Provider` | — |
| `habitsProvider` / `goalsProvider` / `tagsProvider` | `FutureProvider` | invalidated by the controller |
| `habitControllerProvider` / `goalControllerProvider` / `tagControllerProvider` | `Provider` | invalidates its list |
| `themeModeProvider` | `StateProvider` | session-only (known limitation) |

## Testing

36 tests, four files, no real database:

- `test/date_utils_test.dart` (11) — date/streak/format helpers.
- `test/entities_test.dart` (6) — model invariants + copyWith.
- `test/use_cases_test.dart` (10) — business rules on in-memory fakes.
- `test/widget_test.dart` (9) — full app flows via `buildApp()`, which wraps
  `HabitFlowApp` in a `ProviderScope` overriding the three repository
  providers with `Fake*Repository` (`test/helpers/fakes.dart`).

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
| Export format | `core/utils/csv_export.dart` |
| New persisted setting | schema bump in `data/models/database.dart` + a `StateProvider`/table |

## Things to be careful about

- **Don't** bypass controllers, edit generated code, or import Flutter into
  `domain/`.
- **Don't** remove the `_unset` sentinel pattern when touching `copyWith`.
- **Don't** re-add machine-specific files (`.flutter_setup.sh`, `.env*`) to
  the repo — they're gitignored for a reason.
- **Do** keep `flutter analyze` at zero issues and all tests green before
  finishing any change.
- The project commits after every successful stage (`feat:`/`fix:`/`build:`/
  `test:`/`chore:`/`docs:` prefixes).
