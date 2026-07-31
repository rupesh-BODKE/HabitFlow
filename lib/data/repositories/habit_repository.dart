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
    final id = await db.insertHabitRow(_toCompanion(habit));
    return habit.copyWith(id: id);
  }

  @override
  Future<Habit> updateHabit(Habit habit) async {
    await db.updateHabitRow(_toCompanion(habit));
    return habit;
  }

  @override
  Future<void> deleteHabit(int id) => db.deleteHabitRow(id);

  HabitsCompanion _toCompanion(Habit habit) {
    return HabitsCompanion(
      id: Value(habit.id),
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
