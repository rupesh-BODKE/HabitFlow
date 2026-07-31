import 'package:drift/drift.dart';

import '../../domain/entities.dart';
import '../models/database.dart';

/// Storage contract for goals.
abstract class GoalRepository {
  Future<List<Goal>> getAllGoals();
  Future<Goal?> getGoalById(int id);
  Future<Goal> insertGoal(Goal goal);
  Future<Goal> updateGoal(Goal goal);
  Future<void> deleteGoal(int id);
}

class DriftGoalRepository implements GoalRepository {
  final AppDatabase db;

  DriftGoalRepository(this.db);

  @override
  Future<List<Goal>> getAllGoals() async {
    final rows = await db.getAllGoalRows();
    return rows.map(_toEntity).toList(growable: false);
  }

  @override
  Future<Goal?> getGoalById(int id) async {
    final row = await db.getGoalRowById(id);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<Goal> insertGoal(Goal goal) async {
    final id = await db.insertGoalRow(_toCompanion(goal));
    return goal.copyWith(id: id);
  }

  @override
  Future<Goal> updateGoal(Goal goal) async {
    await db.updateGoalRow(_toCompanion(goal));
    return goal;
  }

  @override
  Future<void> deleteGoal(int id) => db.deleteGoalRow(id);

  GoalsCompanion _toCompanion(Goal goal) {
    return GoalsCompanion(
      id: Value(goal.id),
      title: Value(goal.title),
      targetDays: Value(goal.targetDays),
      completedDays: Value(goal.completedDays),
      startDate: Value(goal.startDate),
      endDate: Value(goal.endDate),
    );
  }

  Goal _toEntity(GoalRow row) {
    return Goal(
      id: row.id,
      title: row.title,
      targetDays: row.targetDays,
      completedDays: row.completedDays,
      startDate: row.startDate,
      endDate: row.endDate,
    );
  }
}
