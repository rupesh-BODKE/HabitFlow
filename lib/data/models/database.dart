// Data Layer - Drift Database with Habit and Goal support
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import 'habit_drift.dart';
import 'tag_drift.dart';
import 'goal_drift.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Habits, Tags, HabitTags, Goals])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
    );
  }

  // Habit queries
  Future<List<Habit>> getAllHabits() async {
    return await select(habits).get();
  }

  Future<Habit?> getHabitById(int id) async {
    return (await (select(habits)..where((h) => h.id.equals(id))).getSingleOrNull());
  }

  Future<int> insertHabit(HabitsCompanion habit) async {
    return await into(habits).insert(habit);
  }

  Future<bool> updateHabit(HabitsCompanion habit) async {
    return await update(habits).replace(habit);
  }

  Future<int> deleteHabit(int id) async {
    return await (delete(habits)..where((h) => h.id.equals(id))).go();
  }

  // Tag queries
  Future<List<Tag>> getAllTags() async {
    return await select(tags).get();
  }

  Future<Tag?> getTagById(int id) async {
    return (await (select(tags)..where((t) => t.id.equals(id))).getSingleOrNull());
  }

  Future<int> insertTag(TagsCompanion tag) async {
    return await into(tags).insert(tag);
  }

  Future<bool> updateTag(TagsCompanion tag) async {
    return await update(tags).replace(tag);
  }

  Future<int> deleteTag(int id) async {
    return await (delete(tags)..where((t) => t.id.equals(id))).go();
  }

  // Habit-Tag association
  Future<void> addTagToHabit(int habitId, int tagId) async {
    await into(habitTags).insert(HabitTagsCompanion(
      habitId: habitId,
      tagId: tagId,
    ));
  }

  Future<List<Tag>> getTagsForHabit(int habitId) async {
    return (await (select(habitTags)
          .join([
            leftOuterJoin(tags, habitTags.tagId.equalsExp(tags.id))
          ])
          .where(habitTags.habitId.equalsExp(habitId))
          .select(tags)))
        .map((row) => row.readTable(tags)!)
        .toList();
  }

  Future<List<Habit>> getHabitsForTag(int tagId) async {
    return (await (select(habitTags)
          .join([
            leftOuterJoin(habits, habitTags.habitId.equalsExp(habits.id))
          ])
          .where(habitTags.tagId.equalsExp(tagId))
          .select(habits)))
        .map((row) => row.readTable(habits)!)
        .toList();
  }

  Future<int> removeTagFromHabit(int habitId, int tagId) async {
    return await (delete(habitTags)
          ..where((ht) =>
              ht.habitId.equals(habitId) & ht.tagId.equals(tagId)))
        .go();
  }

  // Goal queries
  Future<List<Goal>> getAllGoals() async {
    return await select(goals).get();
  }

  Future<Goal?> getGoalById(int id) async {
    return (await (select(goals)..where((g) => g.id.equals(id))).getSingleOrNull());
  }

  Future<int> insertGoal(GoalsCompanion goal) async {
    return await into(goals).insert(goal);
  }

  Future<bool> updateGoal(GoalsCompanion goal) async {
    return await update(goals).replace(goal);
  }

  Future<int> deleteGoal(int id) async {
    return await (delete(goals)..where((g) => g.id.equals(id))).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'habitflow.db'));
    if (kIsWeb) {
      throw UnsupportedError('Web not supported');
    }
    return NativeDatabase.createInBackground(file);
  });
}