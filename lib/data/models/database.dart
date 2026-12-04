import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

/// Habits stored locally. Completion history lives in [HabitCompletions] —
/// one row per completed day — since schema v2. (`streakCount` and
/// `lastCompleted` remain as a write-through cache; readers recompute both
/// from the completions table so they can never go stale.)
@DataClassName('HabitRow')
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  DateTimeColumn get scheduledTime => dateTime().nullable()();
  TextColumn get tag => text().nullable()();
  IntColumn get streakCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastCompleted => dateTime().nullable()();
}

/// One completed calendar day per habit, stored as `yyyy-MM-dd`.
///
/// Replaces the denormalized pipe-separated `completion_dates` text column
/// from schema v1. Deliberately has **no foreign key**: `update().replace()`
/// issues `REPLACE INTO`, which would fire an `ON DELETE CASCADE` and wipe
/// the whole completion history on every habit update. The repository
/// deletes completion rows explicitly instead.
///
/// The unique index on (habit_id, completed_day) also serves as the lookup
/// index for "all completions of a habit" (leftmost prefix) and makes the
/// v1 backfill idempotent.
@DataClassName('HabitCompletionRow')
class HabitCompletions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habitId => integer()();
  TextColumn get completedDay => text().withLength(min: 10, max: 10)();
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

/// Unique index enforcing one row per (habit, day). Exposed so the v1→v2
/// migration and tests share the exact statement.
const String createHabitCompletionIndexSql =
    'CREATE UNIQUE INDEX IF NOT EXISTS habit_completions_habit_day '
    'ON habit_completions (habit_id, completed_day)';

/// Splits the legacy pipe-separated `completion_dates` column (v1) into one
/// `yyyy-MM-dd` row per completed day.
///
/// A recursive-CTE tokenizer walks each habit's string; `INSERT OR IGNORE`
/// plus the unique index makes duplicate dates inside a legacy cell
/// idempotent. Empty cells contribute nothing. Exposed so the migration test
/// can exercise the exact statement.
const String backfillHabitCompletionsSql = '''
WITH RECURSIVE split(habit_id, rem, day) AS (
  SELECT id, completion_dates, NULL
    FROM habits
   WHERE completion_dates <> ''
  UNION ALL
  SELECT habit_id,
         CASE WHEN instr(rem, '|') > 0
              THEN substr(rem, instr(rem, '|') + 1)
              ELSE '' END,
         CASE WHEN instr(rem, '|') > 0
              THEN substr(rem, 1, instr(rem, '|') - 1)
              ELSE rem END
    FROM split
   WHERE rem <> ''
)
INSERT OR IGNORE INTO habit_completions (habit_id, completed_day)
SELECT habit_id, substr(day, 1, 10)
  FROM split
 WHERE day IS NOT NULL AND day <> ''
''';

@DriftDatabase(tables: [Habits, Goals, Tags, HabitCompletions])
class AppDatabase extends _$AppDatabase {
  /// Opens the on-disk database. The connection is lazy: the file is only
  /// created on the first query, so constructing an [AppDatabase] is cheap.
  AppDatabase() : super(_openConnection());

  /// Opens against an explicit executor (used by tests).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        await customStatement(createHabitCompletionIndexSql);
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          // v1 -> v2: normalize the pipe-separated `completion_dates`
          // column into the `habit_completions` table. The old column is
          // left in place but unused: SQLite below 3.35 cannot drop
          // columns reliably and a full table rebuild would risk the
          // user's completion history.
          await m.createTable(habitCompletions);
          await customStatement(createHabitCompletionIndexSql);
          await customStatement(backfillHabitCompletionsSql);
        }
      },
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

  // ---- Habit completions ----

  Future<List<HabitCompletionRow>> getAllCompletions() =>
      select(habitCompletions).get();

  Future<List<HabitCompletionRow>> getCompletionsForHabit(int habitId) =>
      (select(habitCompletions)..where((c) => c.habitId.equals(habitId)))
          .get();

  /// Adds one completed day, ignoring a duplicate (habit, day) pair.
  Future<void> insertCompletionIfAbsent(int habitId, String day) async {
    await into(habitCompletions).insert(
          HabitCompletionsCompanion.insert(
            habitId: habitId,
            completedDay: day,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> deleteCompletion(int habitId, String day) async {
    await (delete(habitCompletions)
          ..where(
              (c) => c.habitId.equals(habitId) & c.completedDay.equals(day)))
        .go();
  }

  Future<void> deleteCompletionsForHabit(int habitId) async {
    await (delete(habitCompletions)..where((c) => c.habitId.equals(habitId)))
        .go();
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