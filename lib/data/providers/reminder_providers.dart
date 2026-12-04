import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/reminder_scheduler.dart';
import 'habit_providers.dart';
import 'settings_providers.dart';

/// The reminder backend. Widget tests override this with
/// [NoOpReminderScheduler]; the real app uses [PlatformReminderScheduler],
/// which is itself a no-op on non-Android platforms.
final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return PlatformReminderScheduler();
});

/// Whether daily reminders are on, backed by persisted settings.
final remindersEnabledProvider =
    NotifierProvider<RemindersNotifier, bool>(RemindersNotifier.new);

class RemindersNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).getRemindersEnabled();

  /// Persists the choice, asks for notification permission when enabling and
  /// re-syncs the scheduled reminders.
  Future<void> setEnabled(bool enabled) async {
    await ref.read(settingsRepositoryProvider).setRemindersEnabled(enabled);
    state = enabled;
    if (enabled) {
      await ref.read(reminderSchedulerProvider).requestPermissions();
    }
    await syncScheduledReminders(ref);
  }
}

/// Reconciles scheduled reminders with the persisted setting and the current
/// habit list. Best-effort: failures are logged, never rethrown.
Future<void> syncScheduledReminders(Ref ref) async {
  try {
    final scheduler = ref.read(reminderSchedulerProvider);
    await scheduler.initialize();
    final enabled =
        ref.read(settingsRepositoryProvider).getRemindersEnabled();
    final habits = await ref.read(habitRepositoryProvider).getAllHabits();
    await scheduler.syncHabits(habits, enabled: enabled);
  } catch (error) {
    debugPrint('HabitFlow: reminder sync failed: $error');
  }
}
