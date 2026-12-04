import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/domain/entities.dart';

void main() {
  group('Habit', () {
    test('isCompletedOn checks the calendar day, not the time', () {
      final habit = Habit(
        name: 'Run',
        completionDates: [DateTime(2026, 1, 1, 9)],
      );
      expect(habit.isCompletedOn(DateTime(2026, 1, 1, 23)), isTrue);
      expect(habit.isCompletedOn(DateTime(2026, 1, 2)), isFalse);
    });

    test('copyWith preserves unset fields', () {
      final habit = Habit(name: 'Run', tag: 'Health', streakCount: 3);
      final renamed = habit.copyWith(name: 'Jog');
      expect(renamed.name, 'Jog');
      expect(renamed.tag, 'Health');
      expect(renamed.streakCount, 3);
    });
  });

  group('Goal', () {
    test('progress is completed / target', () {
      final goal = Goal(
        title: 'G',
        targetDays: 4,
        completedDays: 2,
        startDate: DateTime(2026),
      );
      expect(goal.progress, 0.5);
    });

    test('progress clamps at 1.0 and isComplete flips', () {
      final goal = Goal(
        title: 'G',
        targetDays: 2,
        completedDays: 5,
        startDate: DateTime(2026),
      );
      expect(goal.progress, 1.0);
      expect(goal.isComplete, isTrue);
    });

    test('daysRemaining never goes negative', () {
      final goal = Goal(
        title: 'G',
        targetDays: 2,
        completedDays: 3,
        startDate: DateTime(2026),
      );
      expect(goal.daysRemaining, 0);
    });

    test('copyWith can clear endDate with an explicit null', () {
      final goal = Goal(
        title: 'G',
        targetDays: 4,
        completedDays: 2,
        startDate: DateTime(2026),
        endDate: DateTime(2026, 1, 5),
      );
      // Unset keeps the value; an explicit null clears it (Habit pattern).
      expect(goal.copyWith().endDate, DateTime(2026, 1, 5));
      expect(goal.copyWith(title: 'H').endDate, DateTime(2026, 1, 5));
      expect(goal.copyWith(endDate: null).endDate, isNull);
    });
  });

  group('Tag', () {
    test('copyWith renames', () {
      expect(const Tag(id: 1, name: 'Work').copyWith(name: 'Focus').name, 'Focus');
    });
  });
}
