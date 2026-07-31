// Data Layer - Goal Repository Interface
abstract class GoalRepository {
  Future<List<Goal>> getAllGoals();
  Future<Goal?> getGoalById(int id);
  Future<int> insertGoal(Goal goal);
  Future<bool> updateGoal(Goal goal);
  Future<int> deleteGoal(int id);
}

// Data Layer - Goal Repository Implementation
import 'package:habit_flow/data/models/database.dart';
import 'package:habit_flow/domain/entities.dart';

class DriftGoalRepository implements GoalRepository {
  final AppDatabase db;

  DriftGoalRepository(this.db);

  @override
  Future<List<Goal>> getAllGoals() async {
    return await db.getAllGoals();
  }

  @override
  Future<Goal?> getGoalById(int id) async {
    final row = await db.getGoalById(id);
    if (row == null) return null;
    return Goal(
      id: row.id,
      title: row.title,
      targetDays: row.targetDays,
      completedDays: row.completedDays,
      startDate: row.startDate,
      endDate: row.endDate,
      progressPercentage: row.progressPercentage,
    );
  }

  @override
  Future<int> insertGoal(Goal goal) async {
    final companion = GoalsCompanion(
      title: goal.title,
      targetDays: goal.targetDays,
      completedDays: goal.completedDays,
      startDate: goal.startDate,
      endDate: goal.endDate,
      progressPercentage: goal.progressPercentage,
    );
    return await db.insertGoal(companion);
  }

  @override
  Future<bool> updateGoal(Goal goal) async {
    final companion = GoalsCompanion(
      id: int.parse(goal.id),
      title: goal.title,
      targetDays: goal.targetDays,
      completedDays: goal.completedDays,
      startDate: goal.startDate,
      endDate: goal.endDate,
      progressPercentage: goal.progressPercentage,
    );
    return await db.updateGoal(companion);
  }

  @override
  Future<int> deleteGoal(int id) async {
    return await db.deleteGoal(id);
  }
}