import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

/// Habits stored locally. Completion dates are stored as a pipe-separated
/// ISO-8601 string (see [core.utils.date_utils.encodeDates]).
@DataClassName('HabitRow')
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  DateTimeColumn get scheduledTime => dateTime().nullable()();
  TextColumn get tag => text().nullable()();
  IntColumn get streakCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastCompleted => dateTime().nullable()();
  TextColumn get completionDates => text().withDefault(const Constant(''))();
}

/// Longer-term goals with a target number of days.
@DataClassName('GoalRow')
class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  IntColumn get targetDays => integer().withDefault(const Constant(21))();
  IntColumn get completedDays => integer().withDefault(const Constant(0))();
  DateTimeColumn get startDate => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get endDate => dateTime().nullable()();
}

/// Labels that can be attached to habits.
@DataClassName('TagRow')
class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 30).unique()();
}

@DriftDatabase(tables: [Habits, Goals, Tags])
class AppDatabase extends _$AppDatabase {
  /// Opens the on-disk database. The connection is lazy: the file is only
  /// created on the first query, so constructing an [AppDatabase] is cheap.
  AppDatabase() : super(_openConnection());

  /// Opens against an explicit executor (used by tests).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) => m.createAll(),
      beforeOpen: (details) async {
        // WAL improves write durability and read/write concurrency on devices.
        await customStatement('PRAGMA journal_mode=WAL');
      },
    );
  }

  // ---- Habits ----

  Future<List<HabitRow>> getAllHabitRows() => select(habits).get();

  Future<HabitRow?> getHabitRowById(int id) =>
      (select(habits)..where((h) => h.id.equals(id))).getSingleOrNull();

  Future<int> insertHabitRow(HabitsCompanion entry) =>
      into(habits).insert(entry);

  Future<bool> updateHabitRow(HabitsCompanion entry) =>
      update(habits).replace(entry);

  Future<void> deleteHabitRow(int id) async {
    await (delete(habits)..where((h) => h.id.equals(id))).go();
  }

  // ---- Goals ----

  Future<List<GoalRow>> getAllGoalRows() => select(goals).get();

  Future<GoalRow?> getGoalRowById(int id) =>
      (select(goals)..where((g) => g.id.equals(id))).getSingleOrNull();

  Future<int> insertGoalRow(GoalsCompanion entry) => into(goals).insert(entry);

  Future<bool> updateGoalRow(GoalsCompanion entry) =>
      update(goals).replace(entry);

  Future<void> deleteGoalRow(int id) async {
    await (delete(goals)..where((g) => g.id.equals(id))).go();
  }

  // ---- Tags ----

  Future<List<TagRow>> getAllTagRows() => select(tags).get();

  Future<TagRow?> getTagRowById(int id) =>
      (select(tags)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertTagRow(TagsCompanion entry) => into(tags).insert(entry);

  Future<bool> updateTagRow(TagsCompanion entry) =>
      update(tags).replace(entry);

  Future<void> deleteTagRow(int id) async {
    await (delete(tags)..where((t) => t.id.equals(id))).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'habitflow.db'));
    return NativeDatabase.createInBackground(file);
  });
}
