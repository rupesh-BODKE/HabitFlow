import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/core/utils/date_utils.dart';
import 'package:habit_flow/data/models/database.dart';
import 'package:habit_flow/data/repositories/goal_repository.dart';
import 'package:habit_flow/data/repositories/habit_repository.dart';
import 'package:habit_flow/data/repositories/tag_repository.dart';
import 'package:habit_flow/domain/entities.dart';

/// Repository tests against a real (in-memory) SQLite database.
///
/// The in-memory fakes used elsewhere re-assign ids themselves, so they
/// cannot catch SQL-level mistakes — e.g. an insert that passes an explicit
/// `id: 0`, which SQLite happily stores as rowid 0 and then rejects every
/// subsequent insert on the primary key.
void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftHabitRepository', () {
    test('ids are assigned sequentially by the database', () async {
      final repo = DriftHabitRepository(db);

      final first = await repo.insertHabit(const Habit(name: 'Read'));
      final second = await repo.insertHabit(const Habit(name: 'Run'));

      expect(first.id, 1);
      expect(second.id, 2);

      final all = await repo.getAllHabits();
      expect(all.map((h) => h.id), <int>[1, 2]);
      expect(all.map((h) => h.name), <String>['Read', 'Run']);
    });

    test('completion history and streak survive a round trip', () async {
      final repo = DriftHabitRepository(db);
      final today = dateOnly(DateTime.now());
      final yesterday = today.subtract(const Duration(days: 1));
      final habit = await repo.insertHabit(Habit(
        name: 'Read',
        tag: 'Health',
        scheduledTime: DateTime(2026, 1, 1, 7, 30),
        completionDates: [yesterday, today],
      ));

      final updated = await repo.updateHabit(habit.copyWith(name: 'Read more'));
      final loaded = await repo.getHabitById(updated.id);

      expect(loaded, isNotNull);
      expect(loaded!.name, 'Read more');
      expect(loaded.tag, 'Health');
      expect(loaded.scheduledTime, DateTime(2026, 1, 1, 7, 30));
      expect(loaded.completionDates, [yesterday, today]);
      // Derived on read: yesterday + today is a live streak of 2.
      expect(loaded.streakCount, 2);
      expect(loaded.lastCompleted, today);
    });

    test('duplicate completion days are stored once', () async {
      final repo = DriftHabitRepository(db);
      final habit = await repo.insertHabit(Habit(
        name: 'Read',
        completionDates: [DateTime(2026, 1, 1), DateTime(2026, 1, 1)],
      ));

      final rows = await db.getAllCompletions();
      expect(rows.where((c) => c.habitId == habit.id), hasLength(1));
    });

    test('update syncs completions as a diff', () async {
      final repo = DriftHabitRepository(db);
      final habit = await repo.insertHabit(Habit(
        name: 'Read',
        completionDates: [DateTime(2026, 1, 1), DateTime(2026, 1, 2)],
      ));

      await repo.updateHabit(habit.copyWith(
        completionDates: [DateTime(2026, 1, 2), DateTime(2026, 1, 3)],
      ));

      final loaded = await repo.getHabitById(habit.id);
      expect(
          loaded!.completionDates, [DateTime(2026, 1, 2), DateTime(2026, 1, 3)]);
    });

    test('streaks go stale when the last completion is older', () async {
      final repo = DriftHabitRepository(db);
      final habit = await repo.insertHabit(Habit(
        name: 'Read',
        // A stale write-through cache must not survive a read...
        streakCount: 7,
        completionDates: [DateTime(2026, 1, 1), DateTime(2026, 1, 2)],
      ));

      final loaded = await repo.getHabitById(habit.id);
      // ...the streak is recomputed from the completions table.
      expect(loaded!.streakCount, 0);
      // lastCompleted still reports the true final completion.
      expect(loaded.lastCompleted, DateTime(2026, 1, 2));
    });

    test('nullable fields can be cleared on update', () async {
      final repo = DriftHabitRepository(db);
      final habit = await repo
          .insertHabit(const Habit(name: 'Read', tag: 'Health'));

      final cleared =
          await repo.updateHabit(habit.copyWith(tag: null, scheduledTime: null));
      final loaded = await repo.getHabitById(cleared.id);

      expect(loaded!.tag, isNull);
      expect(loaded.scheduledTime, isNull);
    });

    test('delete removes the row and its completions', () async {
      final repo = DriftHabitRepository(db);
      final habit = await repo.insertHabit(Habit(
        name: 'Read',
        completionDates: [DateTime(2026, 1, 1)],
      ));

      await repo.deleteHabit(habit.id);
      expect(await repo.getAllHabits(), isEmpty);
      expect(await repo.getHabitById(habit.id), isNull);
      expect(await db.getAllCompletions(), isEmpty);
    });
  });

  group('AppDatabase migration v1 -> v2', () {
    test('backfills habit_completions from completion_dates', () async {
      final executor = NativeDatabase.memory();
      // Drift's generated table definitions only become known after a
      // database has opened once on this executor, so the first open runs
      // the full v2 create (and bumps user_version to 2), and the v1 shape
      // is then re-created over the top of it — dropping the generated
      // tables, restoring the legacy habits table, and resetting the
      // schema version. The next open (first query) sees v1 and runs the
      // real onUpgrade ladder.
      final seed = AppDatabase.forTesting(executor);
      await seed.customStatement('SELECT 1');
      addTearDown(seed.close);

      await seed.customStatement('DROP TABLE IF EXISTS habit_completions');
      await seed.customStatement('DROP TABLE IF EXISTS goals');
      await seed.customStatement('DROP TABLE IF EXISTS tags');
      await seed.customStatement('DROP TABLE IF EXISTS habits');
      await seed.customStatement('''
        CREATE TABLE habits (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          scheduled_time INTEGER,
          tag TEXT,
          streak_count INTEGER NOT NULL DEFAULT 0,
          last_completed INTEGER,
          completion_dates TEXT NOT NULL DEFAULT ''
        )''');
      await seed.customStatement(
          "INSERT INTO habits (id, name, completion_dates) VALUES "
          "(1, 'Read', '2026-01-01T00:00:00.000|2026-01-02T00:00:00.000')");
      await seed.customStatement(
          "INSERT INTO habits (id, name, completion_dates) "
          "VALUES (2, 'Run', '')");
      await seed.customStatement(
          "INSERT INTO habits (id, name, completion_dates) VALUES "
          "(3, 'Dup', '2026-02-01T00:00:00.000|2026-02-01T00:00:00.000')");
      await seed.customStatement('PRAGMA user_version = 1');

      // Re-opening the same instance re-runs the open sequence against the
      // v1 shape; if drift skipped the migration the v2 queries below
      // would simply fail (no habit_completions table), which is the point.
      final repo = DriftHabitRepository(seed);
      final habits = await repo.getAllHabits();
      expect(habits.map((h) => h.name), <String>['Read', 'Run', 'Dup']);

      final completions = await seed.getAllCompletions();
      expect(
        completions.map((c) => '${c.habitId}:${c.completedDay}').toSet(),
        <String>{'1:2026-01-01', '1:2026-01-02', '3:2026-02-01'},
      );

      // The migrated database is fully writable afterwards.
      final fresh = await repo
          .insertHabit(Habit(name: 'New', completionDates: [DateTime(2026, 5, 1)]));
      expect((await repo.getHabitById(fresh.id))!.completionDates,
          [DateTime(2026, 5, 1)]);
    });
  });

  group('DriftGoalRepository', () {
    test('ids are assigned sequentially by the database', () async {
      final repo = DriftGoalRepository(db);

      final first = await repo.insertGoal(Goal(
        title: 'Novel',
        targetDays: 30,
        startDate: DateTime(2026, 1, 1),
      ));
      final second = await repo.insertGoal(Goal(
        title: 'Run a half marathon',
        targetDays: 120,
        startDate: DateTime(2026, 2, 1),
      ));

      expect(first.id, 1);
      expect(second.id, 2);
      expect((await repo.getAllGoals()).map((g) => g.id), <int>[1, 2]);
    });

    test('progress fields survive a round trip', () async {
      final repo = DriftGoalRepository(db);
      final goal = await repo.insertGoal(Goal(
        title: 'Novel',
        targetDays: 30,
        completedDays: 10,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 11),
      ));

      final loaded = await repo.getGoalById(goal.id);
      expect(loaded!.targetDays, 30);
      expect(loaded.completedDays, 10);
      expect(loaded.startDate, DateTime(2026, 1, 1));
      expect(loaded.endDate, DateTime(2026, 1, 11));
    });
  });

  group('DriftTagRepository', () {
    test('insert, rename and delete', () async {
      final repo = DriftTagRepository(db);

      final tag = await repo.insertTag('Health');
      expect(tag.id, 1);

      final renamed = await repo.updateTag(tag.id, 'Wellness');
      expect(renamed.name, 'Wellness');
      expect((await repo.getAllTags()).single.name, 'Wellness');

      await repo.deleteTag(tag.id);
      expect(await repo.getAllTags(), isEmpty);
    });
  });
}