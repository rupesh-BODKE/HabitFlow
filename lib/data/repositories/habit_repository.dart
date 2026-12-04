import 'package:drift/drift.dart';

import '../../core/utils/date_utils.dart';
import '../../domain/entities.dart';
import '../models/database.dart';

/// Storage contract for habits. Implementations hide the persistence backend
/// (currently Drift/SQLite) behind a clean domain-facing interface.
abstract class HabitRepository {
  Future<List<Habit>> getAllHabits();
  Future<Habit?> getHabitById(int id);
  Future<Habit> insertHabit(Habit habit);
  Future<Habit> updateHabit(Habit habit);
  Future<void> deleteHabit(int id);
}

class DriftHabitRepository implements HabitRepository {
  final AppDatabase db;

  DriftHabitRepository(this.db);

  @override
  Future<List<Habit>> getAllHabits() async {
    final rows = await db.getAllHabitRows();
    return rows.map(_toEntity).toList(growable: false);
  }

  @override
  Future<Habit?> getHabitById(int id) async {
    final row = await db.getHabitRowById(id);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<Habit> insertHabit(Habit habit) async {
    // The id is deliberately omitted on insert so SQLite assigns the rowid.
    // Passing an explicit 0 would store rowid 0 and make the *next* insert
    // fail with a primary-key violation (see test/drift_repositories_test.dart).
    final id = await db.insertHabitRow(_toCompanion(habit, withId: false));
    return habit.copyWith(id: id);
  }

  @override
  Future<Habit> updateHabit(Habit habit) async {
    await db.updateHabitRow(_toCompanion(habit));
    return habit;
  }

  @override
  Future<void> deleteHabit(int id) => db.deleteHabitRow(id);

  HabitsCompanion _toCompanion(Habit habit, {bool withId = true}) {
    return HabitsCompanion(
      id: withId ? Value(habit.id) : const Value.absent(),
      name: Value(habit.name),
      scheduledTime: Value(habit.scheduledTime),
      tag: Value(habit.tag),
      streakCount: Value(habit.streakCount),
      lastCompleted: Value(habit.lastCompleted),
      completionDates: Value(encodeDates(habit.completionDates)),
    );
  }

  Habit _toEntity(HabitRow row) {
    return Habit(
      id: row.id,
      name: row.name,
      scheduledTime: row.scheduledTime,
      tag: row.tag,
      streakCount: row.streakCount,
      lastCompleted: row.lastCompleted,
      completionDates: decodeDates(row.completionDates),
    );
  }
}
