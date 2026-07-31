import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/domain/use_cases.dart';

import 'helpers/fakes.dart';

void main() {
  group('AddHabitUseCase', () {
    test('persists the habit and assigns an id', () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Read');
      expect(habit.id, greaterThan(0));
      expect((await repo.getAllHabits()).single.name, 'Read');
    });
  });

  group('DeleteHabitUseCase', () {
    test('removes the habit', () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Read');
      await DeleteHabitUseCase(repo).call(habit.id);
      expect(await repo.getAllHabits(), isEmpty);
    });
  });

  group('ToggleHabitCompletionUseCase', () {
    test('completing a day sets streak and lastCompleted', () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Run');
      final updated =
          await ToggleHabitCompletionUseCase(repo).call(habit, DateTime(2026, 1, 1));
      expect(updated.isCompletedOn(DateTime(2026, 1, 1)), isTrue);
      expect(updated.streakCount, 1);
      expect(updated.lastCompleted, DateTime(2026, 1, 1));
    });

    test('toggling off removes the day and recomputes the streak', () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Run');
      final useCase = ToggleHabitCompletionUseCase(repo);

      var current = await useCase.call(habit, DateTime(2026, 1, 1));
      current = await useCase.call(current, DateTime(2026, 1, 2));
      expect(current.streakCount, 2);

      current = await useCase.call(current, DateTime(2026, 1, 2));
      expect(current.isCompletedOn(DateTime(2026, 1, 2)), isFalse);
      expect(current.streakCount, 1);
      expect(current.lastCompleted, DateTime(2026, 1, 1));
    });

    test('persists the change in the repository', () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Run');
      await ToggleHabitCompletionUseCase(repo).call(habit, DateTime(2026, 1, 1));
      expect((await repo.getAllHabits()).single.streakCount, 1);
    });
  });

  group('Goal progress use cases', () {
    test('increment finishes the goal at the target and stamps endDate', () async {
      final repo = FakeGoalRepository();
      var goal = await AddGoalUseCase(repo).call(
        title: 'Novel',
        targetDays: 2,
        startDate: DateTime(2026, 1, 1),
      );
      goal = await IncrementGoalProgressUseCase(repo).call(goal);
      goal = await IncrementGoalProgressUseCase(repo).call(goal);
      expect(goal.isComplete, isTrue);
      expect(goal.endDate, isNotNull);
    });

    test('decrement reopens a finished goal', () async {
      final repo = FakeGoalRepository();
      var goal = await AddGoalUseCase(repo).call(
        title: 'Novel',
        targetDays: 2,
        startDate: DateTime(2026, 1, 1),
      );
      goal = await IncrementGoalProgressUseCase(repo).call(goal);
      goal = await IncrementGoalProgressUseCase(repo).call(goal);
      goal = await DecrementGoalProgressUseCase(repo).call(goal);
      expect(goal.isComplete, isFalse);
      expect(goal.endDate, isNull);
    });

    test('decrement never goes below zero', () async {
      final repo = FakeGoalRepository();
      var goal = await AddGoalUseCase(repo).call(
        title: 'Novel',
        targetDays: 3,
        startDate: DateTime(2026, 1, 1),
      );
      goal = await DecrementGoalProgressUseCase(repo).call(goal);
      expect(goal.completedDays, 0);
    });
  });

  group('Tag use cases', () {
    test('add and rename a tag', () async {
      final repo = FakeTagRepository();
      final tag = await AddTagUseCase(repo).call('Work');
      expect(tag.id, greaterThan(0));
      final renamed = await RenameTagUseCase(repo).call(tag.id, 'Focus');
      expect(renamed.name, 'Focus');
      expect((await repo.getAllTags()).single.name, 'Focus');
    });

    test('delete a tag', () async {
      final repo = FakeTagRepository();
      final tag = await AddTagUseCase(repo).call('Work');
      await DeleteTagUseCase(repo).call(tag.id);
      expect(await repo.getAllTags(), isEmpty);
    });
  });
}
