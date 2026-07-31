# HabitFlow

A production-ready, offline-first habit tracking application for Android.

HabitFlow helps you build routines: track daily habits, keep streaks, work
toward multi-day goals, and group everything with tags — all stored locally on
your device.

## Features

- **Habits** — add, edit, delete, search and complete habits. Completing a day
  updates your streak automatically; tap again to undo.
- **Goals** — multi-day targets with a progress bar. Mark a day complete and
  the goal closes out once you hit your target.
- **Statistics** — headline numbers (habits, completions, best streak, this
  week) plus a 7-day completion chart.
- **Tags** — lightweight labels to organise habits.
- **Data export** — share everything as a CSV file from Settings.
- **Dark mode** — toggle from Settings (defaults to system theme).
- **Offline-first** — all data lives in a local SQLite database (via Drift);
  no account, no network, no server.

## Architecture

```
lib/
  core/          Theme, shared date/time utilities, CSV export, settings
  domain/        Entities and use cases (business rules, streak logic)
  data/          Drift/SQLite schema, repositories, Riverpod providers
  presentation/  Material 3 UI: shell, habits, goals, stats, tags, settings
```

- **State management:** [Riverpod](https://riverpod.dev/)
- **Persistence:** [Drift](https://drift.simonbinder.eu/) (type-safe SQLite)
- **Charts:** [fl_chart](https://github.com/imaNNeo/fl_chart)

## Getting started

Prerequisites: Flutter 3.19+ and an Android toolchain.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release
```

The release APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Release signing

Signing credentials live in `android/key.properties` (gitignored):

```
storePassword=…
keyPassword=…
keyAlias=…
storeFile=habitflow-release.jks
```

When `key.properties` is absent, release builds fall back to the debug key so
`flutter run --release` keeps working on a fresh checkout. Never commit the
keystore or `key.properties`.

## Testing

- `test/date_utils_test.dart` — date/streak helpers
- `test/entities_test.dart` — domain model invariants
- `test/use_cases_test.dart` — business rules against in-memory fakes
- `test/widget_test.dart` — end-to-end widget flows

## License

Private project. All rights reserved.
