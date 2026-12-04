import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/core/utils/date_utils.dart';
import 'package:habit_flow/domain/entities.dart';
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
      final today = dateOnly(DateTime.now());
      final updated =
          await ToggleHabitCompletionUseCase(repo).call(habit, today);
      expect(updated.isCompletedOn(today), isTrue);
      expect(updated.streakCount, 1);
      expect(updated.lastCompleted, today);
    });

    test('toggling off removes the day and recomputes the streak', () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Run');
      final useCase = ToggleHabitCompletionUseCase(repo);
      final today = dateOnly(DateTime.now());
      final yesterday = today.subtract(const Duration(days: 1));

      var current = await useCase.call(habit, yesterday);
      current = await useCase.call(current, today);
      expect(current.streakCount, 2);

      current = await useCase.call(current, today);
      expect(current.isCompletedOn(today), isFalse);
      expect(current.streakCount, 1);
      expect(current.lastCompleted, yesterday);
    });

    test('persists the change in the repository', () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Run');
      await ToggleHabitCompletionUseCase(repo)
          .call(habit, dateOnly(DateTime.now()));
      expect((await repo.getAllHabits()).single.streakCount, 1);
    });
  });

  group('SetHabitCompletionDaysUseCase', () {
    test('replaces the history, drops duplicates, recomputes derived fields',
        () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Run');
      final today = dateOnly(DateTime.now());
      final yesterday = today.subtract(const Duration(days: 1));
      final threeDaysAgo = today.subtract(const Duration(days: 3));

      final updated = await SetHabitCompletionDaysUseCase(repo).call(habit, [
        today,
        threeDaysAgo,
        yesterday,
        yesterday, // duplicate collapses
      ]);

      expect(updated.completionDates, [threeDaysAgo, yesterday, today]);
      // The day-before-yesterday gap breaks the chain: yesterday + today.
      expect(updated.streakCount, 2);
      expect(updated.lastCompleted, today);
      expect((await repo.getHabitById(habit.id))!.completionDates,
          [threeDaysAgo, yesterday, today]);
    });

    test('an empty selection clears the history', () async {
      final repo = FakeHabitRepository();
      final habit = await AddHabitUseCase(repo).call(name: 'Run');
      await ToggleHabitCompletionUseCase(repo)
          .call(habit, dateOnly(DateTime.now()));

      final cleared =
          await SetHabitCompletionDaysUseCase(repo).call(habit, const []);

      expect(cleared.completionDates, isEmpty);
      expect(cleared.streakCount, 0);
      expect(cleared.lastCompleted, isNull);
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
      final habitRepo = FakeHabitRepository();
      final tag = await AddTagUseCase(repo).call('Work');
      expect(tag.id, greaterThan(0));
      final renamed =
          await RenameTagUseCase(repo, habitRepo).call(tag.id, 'Focus');
      expect(renamed.name, 'Focus');
      expect((await repo.getAllTags()).single.name, 'Focus');
    });

    test('renaming a tag propagates the new name to habits', () async {
      final tagRepo = FakeTagRepository([const Tag(id: 1, name: 'Health')]);
      final habitRepo = FakeHabitRepository([
        Habit(id: 1, name: 'Read', tag: 'Health'),
        Habit(id: 2, name: 'Run', tag: 'Health'),
        Habit(id: 3, name: 'Meditate'),
        Habit(id: 4, name: 'Journal', tag: 'Work'),
      ]);

      await RenameTagUseCase(tagRepo, habitRepo).call(1, 'Wellness');

      final habits = {for (final h in await habitRepo.getAllHabits()) h.id: h};
      expect(habits[1]!.tag, 'Wellness');
      expect(habits[2]!.tag, 'Wellness');
      expect(habits[3]!.tag, isNull);
      expect(habits[4]!.tag, 'Work');
      expect((await tagRepo.getAllTags()).single.name, 'Wellness');
    });

    test('delete a tag', () async {
      final repo = FakeTagRepository();
      final tag = await AddTagUseCase(repo).call('Work');
      await DeleteTagUseCase(repo).call(tag.id);
      expect(await repo.getAllTags(), isEmpty);
    });
  });
}
