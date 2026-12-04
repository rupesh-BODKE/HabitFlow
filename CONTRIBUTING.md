# Contributing to HabitFlow

Thanks for taking the time to contribute! HabitFlow is an open, offline-first
habit tracker, and every contribution — a bug report, a typo fix, a feature —
is welcome.

By contributing, you agree that your contributions are licensed under the same
[MIT License](./LICENSE) as the project.

## Table of contents

- [Code of conduct](#code-of-conduct)
- [How to report a bug](#how-to-report-a-bug)
- [How to suggest a feature](#how-to-suggest-a-feature)
- [Development setup](#development-setup)
- [Repository conventions](#repository-conventions)
- [Commit message style](#commit-message-style)
- [Pull request process](#pull-request-process)

## Code of conduct

Be respectful and constructive. This project has no formal CoC document, so
the short version applies: assume good faith, disagree on the code not the
person, and keep the discussion about the work. Harassment or personal attacks
are not acceptable.

## How to report a bug

Open an issue and include:

1. **What you expected** and **what actually happened**.
2. Steps to reproduce (a fresh checkout helps).
3. Your environment: Flutter/Dart versions (`flutter --version`), Android
   SDK level, device/emulator.
4. Whether the app was a debug or release build, and whether it was
   installed from an APK or a debug `flutter run`.

## How to suggest a feature

Open an issue describing the problem you're trying to solve and how the feature
would help. The maintainers will discuss fit with the existing roadmap (see
[PROJECT_DOCUMENTATION.md](./PROJECT_DOCUMENTATION.md#15-future-roadmap)).
Small, well-scoped proposals are the easiest to merge.

## Development setup

Prerequisites: Flutter **3.19+** and an Android toolchain.

```sh
# 1. Clone
git clone <repository-url> habit_flow
cd habit_flow

# 2. Install dependencies
flutter pub get

# 3. Regenerate Drift code (database.g.dart is committed; regenerate after
#    changing any table definition in lib/data/models/database.dart)
dart run build_runner build --delete-conflicting-outputs
#    No local toolchain? The Codegen workflow does this on CI and commits the
#    result back to your branch: gh workflow run codegen.yml --ref <branch>

# 4. Verify: analyzer at zero issues, all tests green
flutter analyze
flutter test

# 5. Run on a device or emulator
flutter run
```

## Repository conventions

Before submitting code, read the architecture section of
[PROJECT_DOCUMENTATION.md](./PROJECT_DOCUMENTATION.md#4-architecture-explanation).
The short version:

- **Architecture:** clean / onion. Domain code must *not* import Flutter or
  anything from `presentation/`. `presentation/` depends on `data/` and
  `domain/`; `data/` depends on `domain/`.
- **Mutations** go through a controller in `data/providers/` that calls a use
  case and then `ref.invalidate(<listProvider>)`. Do not bypass the
  controllers to write directly from the UI.
- **Nullable clearing:** when a nullable field must be settable to `null` in a
  `copyWith`, use the `_unset` sentinel pattern (see `Habit.copyWith`). A
  plain `?? this.field` merge silently ignores `null`.
- **Style:** the analyzer uses the recommended `flutter_lints` set. Keep
  `flutter analyze` at **zero issues**.
- **Formatting:** `dart format` before committing.

### Testing

- Business-logic tests use the in-memory fakes in `test/helpers/fakes.dart`.
  The one deliberate exception is `test/drift_repositories_test.dart`, which
  runs the real repositories against in-memory SQLite (`NativeDatabase.memory()`)
  — fakes re-assign ids themselves and cannot catch SQL-level bugs (an
  explicit `id: 0` insert shipped broken in v1.0.0 for exactly this reason).
  Never pass an explicit id on Drift inserts.
- **Schema changes:** bump `schemaVersion`, add an `onUpgrade` step, and
  extend the migration test in `test/drift_repositories_test.dart` (it
  recreates the previous schema by hand and runs the real upgrade). Migration
  SQL that lives in named constants (`backfillHabitCompletionsSql`, …) is
  reused verbatim by the test, so what you test is what ships.
- Widget tests build the real `HabitFlowApp` inside a `ProviderScope` that
  overrides the repository, settings and reminder-scheduler providers (see
  `buildApp()` in `test/widget_test.dart`). Keep platform plugins out of
  widget tests: `NoOpReminderScheduler` and the `Platform.isAndroid` guards
  make that automatic.
- Add tests alongside any change to behavior. Existing suites to extend:
  `test/date_utils_test.dart`, `test/entities_test.dart`,
  `test/use_cases_test.dart`, `test/widget_test.dart`,
  `test/csv_import_test.dart`, `test/drift_repositories_test.dart`.

**Known test-writing pitfalls** (they have bitten contributors before):

- `IndexedStack` keeps offstage tabs in the widget tree, but **offstage
  children are excluded from `find`** — scope tab finders to the
  `NavigationBar` (see the `goToTab` helper).
- Lazy `ListView`s don't build below-fold children in a small test viewport —
  use `tester.dragUntilVisible` (see the statistics chart test).

### Localization

- All user-facing strings live in `lib/l10n/app_en.arb` (the template, with
  placeholder metadata) and `lib/l10n/app_hi.arb` (Hindi). Never hardcode UI
  text in widgets — use `AppLocalizations.of(context)!` (see any page for the
  pattern, including placeholders and the `habitCount` plural).
- After editing an ARB file run `flutter gen-l10n` (or dispatch the Codegen
  workflow, which also runs it). The generated `lib/l10n/app_localizations*.dart`
  files are committed, same convention as `database.g.dart`.
- **Adding a language:** copy `app_en.arb` to `app_<locale>.arb`, translate
  the values (keep the placeholders), and it is picked up automatically —
  `AppLocalizations.supportedLocales` is generated from the ARB files. To
  offer it in the Settings selector, also extend the `AppLanguage` enum in
  `settings_providers.dart` and the locale mapping in `app.dart`.
- Widget tests run with the `en` locale and keep asserting English strings;
  if you add a user-visible flow, add a Hindi smoke check alongside.

## Commit message style

Conventional-commit prefixes, matching the existing history:

```
feat: add CSV import
fix: persist dark-mode preference
build: upgrade drift to 2.20
test: cover goal reopen edge case
chore: update README links
docs: clarify streak computation
```

Use a short imperative subject (≤ 72 chars) and, for non-trivial changes, a
body explaining the *why*. Wrap at 72 columns.

## Pull request process

1. Fork the repo and create a branch off `main` (`fix/…`, `feat/…`,
   `docs/…`, `chore/…`).
2. Make your change; keep it focused. A PR that does one thing reviews and
   merges much faster.
3. Run `dart format .`, `flutter analyze` and `flutter test` locally — all
   must pass.
4. Open a pull request. Describe what changed and why, and reference any
   related issue (`Fixes #123`).
5. CI (`.github/workflows/ci.yml`) runs `pub get → gen-l10n → codegen →
   analyze → test` plus a debug-APK build job on every PR; it must be green
   before merge.
6. Expect review feedback. Please don't take it personally — the goal is a
   codebase that stays clean, tested, and easy to maintain.
