import '../core/utils/date_utils.dart';
import '../data/repositories/goal_repository.dart';
import '../data/repositories/habit_repository.dart';
import '../data/repositories/tag_repository.dart';
import 'entities.dart';

/// ---- Habits ----

class GetAllHabits {
  final HabitRepository repository;
  GetAllHabits(this.repository);

  Future<List<Habit>> call() => repository.getAllHabits();
}

class AddHabitUseCase {
  final HabitRepository repository;
  AddHabitUseCase(this.repository);

  Future<Habit> call({
    required String name,
    DateTime? scheduledTime,
    String? tag,
  }) {
    return repository.insertHabit(
      Habit(name: name, scheduledTime: scheduledTime, tag: tag),
    );
  }
}

class UpdateHabitUseCase {
  final HabitRepository repository;
  UpdateHabitUseCase(this.repository);

  Future<Habit> call(Habit habit) => repository.updateHabit(habit);
}

class DeleteHabitUseCase {
  final HabitRepository repository;
  DeleteHabitUseCase(this.repository);

  Future<void> call(int id) => repository.deleteHabit(id);
}

/// Toggles whether [habit] was completed on [day], recomputing the streak.
class ToggleHabitCompletionUseCase {
  final HabitRepository repository;
  ToggleHabitCompletionUseCase(this.repository);

  Future<Habit> call(Habit habit, DateTime day) async {
    final dates = [...habit.completionDates];
    if (habit.isCompletedOn(day)) {
      dates.removeWhere((d) => isSameDay(d, day));
    } else if (!dates.any((d) => isSameDay(d, day))) {
      dates.add(dateOnly(day));
    }
    dates.sort();
    final updated = habit.copyWith(
      completionDates: dates,
      lastCompleted: dates.isEmpty ? null : dates.last,
      streakCount: computeStreak(dates),
    );
    return repository.updateHabit(updated);
  }
}

/// Replaces [habit]'s completion history with exactly [days] — the
/// streak-recovery / backfill operation behind the "Backfill days" dialog.
///
/// Days outside the dialog's visible window must be included by the caller
/// (the dialog seeds its selection with the habit's full history) or they
/// would be silently dropped.
class SetHabitCompletionDaysUseCase {
  final HabitRepository repository;
  SetHabitCompletionDaysUseCase(this.repository);

  Future<Habit> call(Habit habit, Iterable<DateTime> days) {
    final dates = days.map(dateOnly).toSet().toList()..sort();
    final updated = habit.copyWith(
      completionDates: dates,
      lastCompleted: dates.isEmpty ? null : dates.last,
      streakCount: computeStreak(dates),
    );
    return repository.updateHabit(updated);
  }
}

/// ---- Goals ----

class AddGoalUseCase {
  final GoalRepository repository;
  AddGoalUseCase(this.repository);

  Future<Goal> call({
    required String title,
    required int targetDays,
    required DateTime startDate,
  }) {
    return repository.insertGoal(
      Goal(title: title, targetDays: targetDays, startDate: startDate),
    );
  }
}

class UpdateGoalUseCase {
  final GoalRepository repository;
  UpdateGoalUseCase(this.repository);

  Future<Goal> call(Goal goal) => repository.updateGoal(goal);
}

class DeleteGoalUseCase {
  final GoalRepository repository;
  DeleteGoalUseCase(this.repository);

  Future<void> call(int id) => repository.deleteGoal(id);
}

/// Marks one more day of [goal] as complete, finishing it once the target
/// number of days is reached.
class IncrementGoalProgressUseCase {
  final GoalRepository repository;
  IncrementGoalProgressUseCase(this.repository);

  Future<Goal> call(Goal goal) async {
    final completed = goal.completedDays + 1;
    final endDate = goal.endDate ??
        (completed >= goal.targetDays ? DateTime.now() : null);
    final updated = Goal(
      id: goal.id,
      title: goal.title,
      targetDays: goal.targetDays,
      completedDays: completed,
      startDate: goal.startDate,
      endDate: endDate,
    );
    return repository.updateGoal(updated);
  }
}

/// Reverts one day of progress. A finished goal may be reopened.
class DecrementGoalProgressUseCase {
  final GoalRepository repository;
  DecrementGoalProgressUseCase(this.repository);

  Future<Goal> call(Goal goal) async {
    final completed = goal.completedDays > 0 ? goal.completedDays - 1 : 0;
    final endDate = completed >= goal.targetDays ? goal.endDate : null;
    final updated = Goal(
      id: goal.id,
      title: goal.title,
      targetDays: goal.targetDays,
      completedDays: completed,
      startDate: goal.startDate,
      endDate: endDate,
    );
    return repository.updateGoal(updated);
  }
}

/// ---- Tags ----

class GetAllTags {
  final TagRepository repository;
  GetAllTags(this.repository);

  Future<List<Tag>> call() => repository.getAllTags();
}

class AddTagUseCase {
  final TagRepository repository;
  AddTagUseCase(this.repository);

  Future<Tag> call(String name) => repository.insertTag(name);
}

class RenameTagUseCase {
  final TagRepository repository;
  final HabitRepository habitRepository;

  RenameTagUseCase(this.repository, this.habitRepository);

  /// Renames the tag and propagates the new name to every habit that
  /// references the old one — habits store tags as a soft name reference,
  /// so without this pass they would keep showing a tag that no longer
  /// exists.
  Future<Tag> call(int id, String newName) async {
    final existing = await repository.getTagById(id);
    final renamed = await repository.updateTag(id, newName);
    final oldName = existing?.name;
    if (oldName != null && oldName != newName) {
      final habits = await habitRepository.getAllHabits();
      for (final habit in habits.where((h) => h.tag == oldName)) {
        await habitRepository.updateHabit(habit.copyWith(tag: newName));
      }
    }
    return renamed;
  }
}

class DeleteTagUseCase {
  final TagRepository repository;
  DeleteTagUseCase(this.repository);

  Future<void> call(int id) => repository.deleteTag(id);
}
