// Data Layer - Repository Interface
import 'package:habit_flow/data/models/habit_drift.dart';
import 'package:habit_flow/domain/entities.dart';

abstract class HabitRepository {
  Future<List<Habit>> getAllHabits();
  Future<Habit?> getHabitById(String id);
  Future<int> insertHabit(Habit habit);
  Future<bool> updateHabit(Habit habit);
  Future<int> deleteHabit(String id);
}

// Data Layer - Repository Implementation
import 'package:habit_flow/data/models/habit_drift.dart';
import 'package:habit_flow/domain/entities.dart';
import 'package:uuid/uuid.dart';

class DriftHabitRepository implements HabitRepository {
  final AppDatabase db;

  DriftHabitRepository(this.db);

  @override
  Future<List<Habit>> getAllHabits() async {
    return await db.getAllHabits();
  }

  @override
  Future<Habit?> getHabitById(String id) async {
    final habit = await db.getHabitById(int.parse(id));
    return habit;
  }

  @override
  Future<int> insertHabit(Habit habit) async {
    final companion = HabitsCompanion(
      name: habit.name,
      scheduledTime: habit.scheduledTime,
      tag: habit.tag,
      streakCount: habit.streakCount,
      lastCompleted: habit.lastCompleted,
      completionDates: habit.completionDates,
      isCompletedToday: habit.isCompletedToday,
    );
    return await db.insertHabit(companion);
  }

  @override
  Future<bool> updateHabit(Habit habit) async {
    final companion = HabitsCompanion(
      id: int.parse(habit.id),
      name: habit.name,
      scheduledTime: habit.scheduledTime,
      tag: habit.tag,
      streakCount: habit.streakCount,
      lastCompleted: habit.lastCompleted,
      completionDates: habit.completionDates,
      isCompletedToday: habit.isCompletedToday,
    );
    return await db.updateHabit(companion);
  }

  @override
  Future<int> deleteHabit(String id) async {
    return await db.deleteHabit(int.parse(id));
  }
}