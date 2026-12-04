import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/core/utils/csv_import.dart';
import 'package:habit_flow/data/services/backup_import_service.dart';
import 'package:habit_flow/domain/entities.dart';

import 'helpers/fakes.dart';

/// A CSV in the exact shape `exportHabitFlowCsv` writes, including a quoted
/// habit name and a quoted multi-date cell (both contain commas).
const exportSample = '''
HabitFlow data export

Habits
Name,Scheduled time,Tag,Streak,Last completed,Completion dates
Read,2026-01-01T07:30:00.000,Health,2,2026-01-02T00:00:00.000,"2026-01-01T00:00:00.000, 2026-01-02T00:00:00.000"
"Meditate, daily",,,,,
Run,,Work,99,2026-01-03T00:00:00.000,2026-01-03T00:00:00.000

Goals
Title,Target days,Completed days,Start date,End date,Progress
Write a book,30,10,2026-01-01T00:00:00.000,,33.3%
Finish a course,120,120,2026-01-01T00:00:00.000,2026-04-30T00:00:00.000,100.0%
''';

void main() {
  group('parseHabitFlowCsv', () {
    test('parses habits and goals from an exported file', () {
      final backup = parseHabitFlowCsv(exportSample);

      expect(backup.habits, hasLength(3));
      expect(backup.goals, hasLength(2));

      final read = backup.habits[0];
      expect(read.name, 'Read');
      expect(read.scheduledTime, DateTime(2026, 1, 1, 7, 30));
      expect(read.tag, 'Health');
      expect(read.completionDates,
          [DateTime(2026, 1, 1), DateTime(2026, 1, 2)]);
      expect(read.streakCount, 2);
      expect(read.lastCompleted, DateTime(2026, 1, 2));

      // A quoted name containing a comma parses as one field.
      final meditate = backup.habits[1];
      expect(meditate.name, 'Meditate, daily');
      expect(meditate.tag, isNull);
      expect(meditate.scheduledTime, isNull);
      expect(meditate.completionDates, isEmpty);
      expect(meditate.streakCount, 0);

      // The stored streak is recomputed from the dates, never trusted.
      final run = backup.habits[2];
      expect(run.name, 'Run');
      expect(run.tag, 'Work');
      expect(run.streakCount, 1);

      final book = backup.goals[0];
      expect(book.title, 'Write a book');
      expect(book.targetDays, 30);
      expect(book.completedDays, 10);
      expect(book.startDate, DateTime(2026, 1, 1));
      expect(book.endDate, isNull);

      final course = backup.goals[1];
      expect(course.title, 'Finish a course');
      expect(course.endDate, DateTime(2026, 4, 30));
    });

    test('clamps out-of-range goal values', () {
      const csv = '''
Habits
Name,Scheduled time,Tag,Streak,Last completed,Completion dates

Goals
Title,Target days,Completed days,Start date,End date,Progress
Weird,-5,99,2026-01-01T00:00:00.000,,0%
''';
      final backup = parseHabitFlowCsv(csv);
      expect(backup.goals.single.targetDays, 1);
      expect(backup.goals.single.completedDays, 1);
    });

    test('throws FormatException when no section is present', () {
      expect(
        () => parseHabitFlowCsv('hello,world\n1,2\n'),
        throwsA(isA<FormatException>()),
      );
    });

    test('throws FormatException on empty input', () {
      expect(
        () => parseHabitFlowCsv('   \n '),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('BackupImportService', () {
    test('imports habits, goals and missing tags into empty repositories',
        () async {
      final habits = FakeHabitRepository();
      final goals = FakeGoalRepository();
      final tags = FakeTagRepository();

      final summary =
          await BackupImportService(
            habitRepository: habits,
            goalRepository: goals,
            tagRepository: tags,
          ).importCsvText(exportSample);

      expect(summary.habitsAdded, 3);
      expect(summary.habitsSkipped, 0);
      expect(summary.goalsAdded, 2);
      expect(summary.goalsSkipped, 0);

      expect(await habits.getAllHabits(), hasLength(3));
      expect(await goals.getAllGoals(), hasLength(2));
      // 'Health' and 'Work' did not exist yet, so both were created.
      final tagNames =
          (await tags.getAllTags()).map((t) => t.name).toSet();
      expect(tagNames, {'Health', 'Work'});
    });

    test('re-importing the same file skips everything', () async {
      final habits = FakeHabitRepository();
      final goals = FakeGoalRepository();
      final tags = FakeTagRepository();
      final service = BackupImportService(
        habitRepository: habits,
        goalRepository: goals,
        tagRepository: tags,
      );

      await service.importCsvText(exportSample);
      final second = await service.importCsvText(exportSample);

      expect(second.habitsAdded, 0);
      expect(second.habitsSkipped, 3);
      expect(second.goalsAdded, 0);
      expect(second.goalsSkipped, 2);
      expect(await habits.getAllHabits(), hasLength(3));
      expect(await goals.getAllGoals(), hasLength(2));
      expect(await tags.getAllTags(), hasLength(2));
    });

    test('duplicate detection is case-insensitive', () async {
      final habits = FakeHabitRepository();
      await habits.insertHabit(const Habit(id: 0, name: 'read'));
      final goals = FakeGoalRepository();

      final summary = await BackupImportService(
        habitRepository: habits,
        goalRepository: goals,
        tagRepository: FakeTagRepository(),
      ).importCsvText(exportSample);

      expect(summary.habitsAdded, 2); // 'Read' skipped, others added
      expect(summary.habitsSkipped, 1);
      expect(await habits.getAllHabits(), hasLength(3));
    });

    test('imported habits keep their completion history', () async {
      final habits = FakeHabitRepository();
      final service = BackupImportService(
        habitRepository: habits,
        goalRepository: FakeGoalRepository(),
        tagRepository: FakeTagRepository(),
      );

      await service.importCsvText(exportSample);
      final read =
          (await habits.getAllHabits()).firstWhere((h) => h.name == 'Read');
      expect(read.completionDates,
          [DateTime(2026, 1, 1), DateTime(2026, 1, 2)]);
      expect(read.streakCount, 2);
      expect(read.tag, 'Health');
    });
  });
}
