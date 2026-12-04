import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities.dart';
import '../../domain/use_cases.dart';
import '../repositories/habit_repository.dart';
import 'database_provider.dart';
import 'reminder_providers.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return DriftHabitRepository(ref.watch(databaseProvider));
});

/// The current list of habits, refreshed whenever a mutation happens.
final habitsProvider = FutureProvider<List<Habit>>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return GetAllHabits(repo).call();
});

/// Exposes habit mutations and invalidates [habitsProvider] after each one.
final habitControllerProvider = Provider<HabitController>((ref) {
  return HabitController(
    repository: ref.watch(habitRepositoryProvider),
    ref: ref,
  );
});

class HabitController {
  final HabitRepository repository;
  final Ref ref;

  HabitController({required this.repository, required this.ref});

  Future<void> add({
    required String name,
    DateTime? scheduledTime,
    String? tag,
  }) async {
    await AddHabitUseCase(repository).call(
      name: name,
      scheduledTime: scheduledTime,
      tag: tag,
    );
    ref.invalidate(habitsProvider);
    await syncReminders();
  }

  Future<void> update(Habit habit) async {
    await UpdateHabitUseCase(repository).call(habit);
    ref.invalidate(habitsProvider);
    await syncReminders();
  }

  Future<void> toggleCompletion(Habit habit, DateTime day) async {
    await ToggleHabitCompletionUseCase(repository).call(habit, day);
    ref.invalidate(habitsProvider);
  }

  /// Replaces the habit's completion history with exactly [days] (backfill /
  /// streak recovery). Scheduled times are unaffected, so no reminder sync.
  Future<void> setCompletionDays(Habit habit, List<DateTime> days) async {
    await SetHabitCompletionDaysUseCase(repository).call(habit, days);
    ref.invalidate(habitsProvider);
  }

  Future<void> delete(Habit habit) async {
    await DeleteHabitUseCase(repository).call(habit.id);
    ref.invalidate(habitsProvider);
    await syncReminders();
  }

  /// Best-effort re-sync of the daily reminder notifications (see
  /// [syncScheduledReminders]). Never throws.
  Future<void> syncReminders() => syncScheduledReminders(ref);
}
