import '../../core/utils/csv_import.dart';
import '../repositories/goal_repository.dart';
import '../repositories/habit_repository.dart';
import '../repositories/tag_repository.dart';

/// What a CSV import added and what it skipped.
class ImportSummary {
  final int habitsAdded;
  final int habitsSkipped;
  final int goalsAdded;
  final int goalsSkipped;

  const ImportSummary({
    this.habitsAdded = 0,
    this.habitsSkipped = 0,
    this.goalsAdded = 0,
    this.goalsSkipped = 0,
  });

  int get skipped => habitsSkipped + goalsSkipped;
}

/// Restores a previously exported CSV backup.
///
/// The merge strategy is "add what is missing": habits and goals whose name
/// (trimmed, case-insensitive) already exists are skipped, everything else
/// is inserted. Tags referenced by imported habits are created when absent.
class BackupImportService {
  final HabitRepository habitRepository;
  final GoalRepository goalRepository;
  final TagRepository tagRepository;

  const BackupImportService({
    required this.habitRepository,
    required this.goalRepository,
    required this.tagRepository,
  });

  Future<ImportSummary> importCsvText(String csvText) async {
    final backup = parseHabitFlowCsv(csvText);

    final existingHabitNames =
        (await habitRepository.getAllHabits())
            .map((h) => h.name.trim().toLowerCase())
            .toSet();
    final existingGoalTitles =
        (await goalRepository.getAllGoals())
            .map((g) => g.title.trim().toLowerCase())
            .toSet();
    final knownTags =
        (await tagRepository.getAllTags())
            .map((t) => t.name.trim().toLowerCase())
            .toSet();

    var habitsAdded = 0;
    var habitsSkipped = 0;
    for (final habit in backup.habits) {
      final key = habit.name.trim().toLowerCase();
      if (key.isEmpty || existingHabitNames.contains(key)) {
        habitsSkipped++;
        continue;
      }
      final tag = habit.tag?.trim();
      if (tag != null && tag.isNotEmpty) {
        final tagKey = tag.toLowerCase();
        if (!knownTags.contains(tagKey)) {
          final created = await tagRepository.insertTag(tag);
          knownTags.add(created.name.trim().toLowerCase());
        }
      }
      await habitRepository.insertHabit(habit);
      existingHabitNames.add(key);
      habitsAdded++;
    }

    var goalsAdded = 0;
    var goalsSkipped = 0;
    for (final goal in backup.goals) {
      final key = goal.title.trim().toLowerCase();
      if (key.isEmpty || existingGoalTitles.contains(key)) {
        goalsSkipped++;
        continue;
      }
      await goalRepository.insertGoal(goal);
      existingGoalTitles.add(key);
      goalsAdded++;
    }

    return ImportSummary(
      habitsAdded: habitsAdded,
      habitsSkipped: habitsSkipped,
      goalsAdded: goalsAdded,
      goalsSkipped: goalsSkipped,
    );
  }
}
