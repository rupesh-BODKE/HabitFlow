import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/csv_export.dart';
import '../repositories/settings_repository.dart';
import '../services/backup_import_service.dart';
import 'goal_providers.dart';
import 'habit_providers.dart';
import 'tag_providers.dart';

/// The `SharedPreferences` instance, loaded in `main()` before the first
/// frame and overridden into the [ProviderScope]. Tests override
/// [settingsRepositoryProvider] instead and never touch this.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return PrefsSettingsRepository(ref.watch(sharedPreferencesProvider));
});

/// Maps a persisted settings string back to a [ThemeMode].
ThemeMode parseThemeMode(String? stored) {
  switch (stored) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

/// The user-selected theme mode, **persisted across app restarts** (v1.1).
final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() =>
      parseThemeMode(ref.read(settingsRepositoryProvider).getThemeMode());

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(settingsRepositoryProvider).setThemeMode(mode.name);
  }
}

/// The UI languages HabitFlow ships with (v1.3).
enum AppLanguage { system, english, hindi }

/// Maps a persisted settings string back to an [AppLanguage].
AppLanguage parseLanguage(String? stored) {
  switch (stored) {
    case 'english':
      return AppLanguage.english;
    case 'hindi':
      return AppLanguage.hindi;
    default:
      return AppLanguage.system;
  }
}

/// The user-selected app language, **persisted across app restarts** (v1.3).
final languageProvider =
    NotifierProvider<LanguageNotifier, AppLanguage>(LanguageNotifier.new);

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() =>
      parseLanguage(ref.read(settingsRepositoryProvider).getLanguage());

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    await ref.read(settingsRepositoryProvider).setLanguage(language.name);
  }
}

/// Settings-screen mutations that touch more than one feature: CSV import.
final settingsControllerProvider = Provider<SettingsController>((ref) {
  return SettingsController(ref: ref);
});

class SettingsController {
  final Ref ref;

  SettingsController({required this.ref});

  /// Exports every habit and goal to CSV and opens the system share sheet.
  /// Reads the repositories directly so the export is always current, even
  /// if the list providers are still loading.
  Future<void> exportData() async {
    final habits = await ref.read(habitRepositoryProvider).getAllHabits();
    final goals = await ref.read(goalRepositoryProvider).getAllGoals();
    await exportHabitFlowCsv(habits: habits, goals: goals);
  }

  /// Imports a previously exported CSV backup and returns a summary of what
  /// was added and what was skipped as an existing duplicate.
  Future<ImportSummary> importBackup(String csvText) async {
    final summary = await BackupImportService(
      habitRepository: ref.read(habitRepositoryProvider),
      goalRepository: ref.read(goalRepositoryProvider),
      tagRepository: ref.read(tagRepositoryProvider),
    ).importCsvText(csvText);
    ref.invalidate(habitsProvider);
    ref.invalidate(goalsProvider);
    ref.invalidate(tagsProvider);
    return summary;
  }
}
