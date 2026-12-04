import 'package:shared_preferences/shared_preferences.dart';

/// Key-value user preferences that survive app restarts.
///
/// Values are stored as plain strings/bools; interpretation (e.g. turning a
/// stored theme string into a `ThemeMode`) lives in the providers layer so
/// this contract stays free of Flutter material types.
abstract class SettingsRepository {
  /// One of `'system'`, `'light'`, `'dark'`. `null` when never set.
  String? getThemeMode();

  Future<void> setThemeMode(String mode);

  /// Whether daily habit reminders are enabled. Defaults to `false`.
  bool getRemindersEnabled();

  Future<void> setRemindersEnabled(bool enabled);

  /// One of `'system'`, `'english'`, `'hindi'`. `null` when never set.
  String? getLanguage();

  Future<void> setLanguage(String language);
}

/// [SettingsRepository] backed by `shared_preferences`.
class PrefsSettingsRepository implements SettingsRepository {
  static const themeModeKey = 'settings.theme_mode';
  static const remindersEnabledKey = 'settings.reminders_enabled';
  static const languageKey = 'settings.language';

  final SharedPreferences _prefs;

  PrefsSettingsRepository(this._prefs);

  @override
  String? getThemeMode() => _prefs.getString(themeModeKey);

  @override
  Future<void> setThemeMode(String mode) =>
      _prefs.setString(themeModeKey, mode);

  @override
  bool getRemindersEnabled() => _prefs.getBool(remindersEnabledKey) ?? false;

  @override
  Future<void> setRemindersEnabled(bool enabled) =>
      _prefs.setBool(remindersEnabledKey, enabled);

  @override
  String? getLanguage() => _prefs.getString(languageKey);

  @override
  Future<void> setLanguage(String language) =>
      _prefs.setString(languageKey, language);
}
