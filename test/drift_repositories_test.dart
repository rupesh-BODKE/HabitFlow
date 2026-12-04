import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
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
      final habit = await repo.insertHabit(Habit(
        name: 'Read',
        tag: 'Health',
        scheduledTime: DateTime(2026, 1, 1, 7, 30),
        streakCount: 2,
        lastCompleted: DateTime(2026, 1, 2),
        completionDates: [DateTime(2026, 1, 1), DateTime(2026, 1, 2)],
      ));

      final updated = await repo.updateHabit(habit.copyWith(name: 'Read more'));
      final loaded = await repo.getHabitById(updated.id);

      expect(loaded, isNotNull);
      expect(loaded!.name, 'Read more');
      expect(loaded.tag, 'Health');
      expect(loaded.scheduledTime, DateTime(2026, 1, 1, 7, 30));
      expect(loaded.streakCount, 2);
      expect(loaded.completionDates,
          [DateTime(2026, 1, 1), DateTime(2026, 1, 2)]);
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

    test('delete removes the row', () async {
      final repo = DriftHabitRepository(db);
      final habit = await repo.insertHabit(const Habit(name: 'Read'));

      await repo.deleteHabit(habit.id);
      expect(await repo.getAllHabits(), isEmpty);
      expect(await repo.getHabitById(habit.id), isNull);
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
