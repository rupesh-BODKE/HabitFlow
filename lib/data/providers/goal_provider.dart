// Presentation Layer - Goal Provider and Use Cases

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_flow/data/repositories/goal_repository.dart';
import 'package:habit_flow/domain/use_cases.dart';
import 'package:habit_flow/domain/entities.dart';

final goalRepositoryProvider = Provider<GoalRepository>((ref) => DriftGoalRepository(AppDatabase()));

// Future Provider for Goals list
final goalsProvider = FutureProvider<Goal>((ref) async {
  final repo = ref.watch(goalRepositoryProvider);
  return GoalUseCase(repo).call();
});

// Action Providers
final addGoal = FunctionProvider<Goal>((ref, Goal goal) async {
  final repo = ref.watch(goalRepositoryProvider);
  return await GoalUseCase(repo).call(goal);
});

final updateGoal = FunctionProvider<Goal>((ref, Goal goal) async {
  final repo = ref.watch(goalRepositoryProvider);
  return await GoalUseCase(repo).call(goal);
});

final deleteGoal = FunctionProvider<int>((ref, int id) async {
  final repo = ref.watch(goalRepositoryProvider);
  return await GoalUseCase(repo).deleteGoal(id);
}

// Use Case for Goals
class GoalUseCase {
  final GoalRepository repository;

  GoalUseCase(this.repository);

  Future<Goal> call(Goal goal) async {
    return await repository.insertGoal(goal);
  }

  Future<Goal> update(Goal goal) async {
    return await repository.updateGoal(goal);
  }

  Future<void> delete(int id) async {
    return await repository.deleteGoal(id);
  }
}