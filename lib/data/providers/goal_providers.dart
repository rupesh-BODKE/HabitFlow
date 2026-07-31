import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities.dart';
import '../../domain/use_cases.dart';
import '../repositories/goal_repository.dart';
import 'database_provider.dart';

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return DriftGoalRepository(ref.watch(databaseProvider));
});

/// The current list of goals, refreshed whenever a mutation happens.
final goalsProvider = FutureProvider<List<Goal>>((ref) {
  final repo = ref.watch(goalRepositoryProvider);
  return repo.getAllGoals();
});

/// Exposes goal mutations and invalidates [goalsProvider] after each one.
final goalControllerProvider = Provider<GoalController>((ref) {
  return GoalController(
    repository: ref.watch(goalRepositoryProvider),
    ref: ref,
  );
});

class GoalController {
  final GoalRepository repository;
  final Ref ref;

  GoalController({required this.repository, required this.ref});

  Future<void> add({
    required String title,
    required int targetDays,
    required DateTime startDate,
  }) async {
    await AddGoalUseCase(repository).call(
      title: title,
      targetDays: targetDays,
      startDate: startDate,
    );
    ref.invalidate(goalsProvider);
  }

  Future<void> update(Goal goal) async {
    await UpdateGoalUseCase(repository).call(goal);
    ref.invalidate(goalsProvider);
  }

  Future<void> delete(Goal goal) async {
    await DeleteGoalUseCase(repository).call(goal.id);
    ref.invalidate(goalsProvider);
  }

  Future<void> increment(Goal goal) async {
    await IncrementGoalProgressUseCase(repository).call(goal);
    ref.invalidate(goalsProvider);
  }

  Future<void> decrement(Goal goal) async {
    await DecrementGoalProgressUseCase(repository).call(goal);
    ref.invalidate(goalsProvider);
  }
}
